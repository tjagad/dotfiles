#! /bin/bash

mkdir -p ~/.local/share/mcps

# gdb-mcp (https://github.com/Ipiano/gdb-mcp)
mkdir -p ~/.local/share/mcps/gdb-mcp-venv
python3 -m venv ~/.local/share/mcps/gdb-mcp-venv
~/.local/share/mcps/gdb-mcp-venv/bin/pip install gdb-mcp
~/.local/share/mcps/gdb-mcp-venv/bin/pip install "mcp>=1.0,<2.0"

# qemu-mcp (https://glama.ai/mcp/servers/0xmortuex/qemu-mcp)
mkdir -p ~/.local/share/mcps/qemu-mcp-venv
python3 -m venv ~/.local/share/mcps/qemu-mcp-venv
~/.local/share/mcps/qemu-mcp-venv/bin/pip install qemu-mcp

# gtags-mcp (https://github.com/harshithsunku/mcp-gtags-server)
mkdir -p ~/.local/share/mcps/mcp-gtags-server-venv
python3 -m venv ~/.local/share/mcps/mcp-gtags-server-venv
~/.local/share/mcps/mcp-gtags-server-venv/bin/pip install mcp-gtags-server
