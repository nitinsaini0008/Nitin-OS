#!/usr/bin/env python3
import sys, os, subprocess, tempfile
out=sys.argv[1]
with tempfile.TemporaryDirectory() as t:
    subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)),"generate-wallpapers.py"),t],check=True,capture_output=True)
    import shutil; shutil.copy(os.path.join(t,"01-nitin-os-cyan.png"),out)
