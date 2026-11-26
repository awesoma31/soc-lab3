"""Finish the IP export of a solution after Vivado HLS 2019.1 fails with "bad lexical cast".

HLS 2019.1 writes the IP revision as YYMMDDHHMM, which no longer fits a 32-bit integer after 2021.
This script puts a valid revision into the generated run_ippack.tcl and runs the packaging again.
Usage (from C:/Users/gwert/ITMO_Labs/soc/lab3):  python export_ip.py [solution1]
"""
import os, re, subprocess, sys

solution = sys.argv[1] if len(sys.argv) > 1 else "solution1"
ip_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), solution, "impl", "ip")
script = os.path.join(ip_dir, "run_ippack.tcl")

text = open(script, encoding="utf-8").read()
text = re.sub(r'set Revision\s+"\d+"', 'set Revision    "2112310000"', text)
open(script, "w", encoding="utf-8").write(text)

env = dict(os.environ)
env.pop("NoDefaultCurrentDirectoryInExePath", None)
vivado = r"C:\Xilinx\Vivado\2019.1\bin\vivado.bat"
subprocess.run([vivado, "-mode", "batch", "-notrace", "-source", "run_ippack.tcl"],
               cwd=ip_dir, env=env, check=True, shell=True)

zips = [f for f in os.listdir(ip_dir) if f.endswith(".zip")]
print("IP archive:", zips if zips else "not created")
