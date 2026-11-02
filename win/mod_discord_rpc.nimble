# Package

version       = "1.0.0"
author        = "David Ralph"
description   = "Discord Rich Presence module for Audacity"
license       = "MIT"

# Dependencies

requires "nim >= 2.0.0"
requires "winim >= 4.0.0"

# Tasks

task dll, "Build the Audacity module DLL":
  selfExec "c mod_discord_rpc.nim"
