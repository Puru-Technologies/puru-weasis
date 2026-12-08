#!/bin/bash
# puru.V deployment options, picked up by weasis-distributions/script/launch-options.sh (its
# "launch-options-site.sh" hook). Copied next to launch-options.sh by .github/workflows/puru-build-windows.yml.
# Loads puru/branding/config/puru-ext.json (copied to conf/) on top of base.json: name, own profile.
commonOptions+=("--java-options" "-Dfelix.extended.config.properties=file:conf/puru-ext.json")
