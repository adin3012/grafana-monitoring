#!/usr/bin/env python3
"""
macOS Disk Space Metrics Exporter
Exposes disk space metrics in Prometheus format for macOS hosts
"""

import subprocess
import time
from http.server import HTTPServer, BaseHTTPRequestHandler

def get_disk_stats():
    """Get disk statistics for macOS root filesystem"""
    try:
        # Use df command to get disk space info
        result = subprocess.run(
            ['df', '-k', '/'],
            capture_output=True,
            text=True,
            check=True
        )
        
        lines = result.stdout.strip().split('\n')
        if len(lines) >= 2:
            # Parse the output: Filesystem 1K-blocks Used Available Capacity Mounted
            parts = lines[1].split()
            if len(parts) >= 6:
                total_kb = int(parts[1])
                used_kb = int(parts[2])
                avail_kb = int(parts[3])
                
                # Convert to bytes
                total_bytes = total_kb * 1024
                used_bytes = used_kb * 1024
                avail_bytes = avail_kb * 1024
                
                return {
                    'total': total_bytes,
                    'used': used_bytes,
                    'avail': avail_bytes
                }
    except Exception as e:
        print(f"Error getting disk stats: {e}")
    
    return None

class MetricsHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/metrics':
            self.send_response(200)
            self.send_header('Content-type', 'text/plain; version=0.0.4')
            self.end_headers()
            
            stats = get_disk_stats()
            if stats:
                metrics = f"""# HELP macos_filesystem_size_bytes Filesystem size in bytes
# TYPE macos_filesystem_size_bytes gauge
macos_filesystem_size_bytes{{mountpoint="/",device="macOS"}} {stats['total']}

# HELP macos_filesystem_avail_bytes Filesystem space available in bytes
# TYPE macos_filesystem_avail_bytes gauge
macos_filesystem_avail_bytes{{mountpoint="/",device="macOS"}} {stats['avail']}

# HELP macos_filesystem_used_bytes Filesystem space used in bytes
# TYPE macos_filesystem_used_bytes gauge
macos_filesystem_used_bytes{{mountpoint="/",device="macOS"}} {stats['used']}
"""
                self.wfile.write(metrics.encode())
            else:
                self.wfile.write(b"# Error getting metrics\n")
        else:
            self.send_response(404)
            self.end_headers()
    
    def log_message(self, format, *args):
        # Suppress default logging
        pass

def run_server(port=9101):
    server = HTTPServer(('0.0.0.0', port), MetricsHandler)
    print(f"macOS Metrics Exporter running on http://localhost:{port}/metrics")
    print("Press Ctrl+C to stop")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nShutting down...")
        server.shutdown()

if __name__ == '__main__':
    run_server()
