#!/usr/bin/env bash
# Wrapper script to run dukezigem with X11/XWayland on Wayland systems
# This prevents GLFW EGL initialization errors

unset WAYLAND_DISPLAY
exec ./zig-out/bin/dukezigem "$@"

