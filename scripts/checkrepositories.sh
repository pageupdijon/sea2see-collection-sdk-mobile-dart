#!/bin/bash

# Ensure a URL parameter is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <publish_to_url>"
    exit 1
fi

PUBLISH_TO_URL="$1"

# Initialize variables
error_folders=()
total_folders=0

# Recursive function to process directories
check_directory() {
    local current_dir="$1"
    
    for dir in "$current_dir"/*; do
        if [ -d "$dir" ]; then
            # Ignore folders named "example"
            if [[ "$(basename "$dir")" == "example" ]]; then
                continue
            fi

            
            # Check if the directory contains a pubspec.yaml file
            if [ -f "$dir/pubspec.yaml" ]; then
                # Check for any publish_to field
                if grep -q "^publish_to:" "$dir/pubspec.yaml"; then
                    # Verify if it matches the provided URL
                    if ! grep -q "publish_to: $PUBLISH_TO_URL" "$dir/pubspec.yaml"; then
                        error_folders+=("$dir")
                    fi
                else
                    error_folders+=("$dir")
                fi
                # Increment the total folder count
                total_folders=$((total_folders + 1))
            fi
            
            # Recursively check subdirectories
            check_directory "$dir"
        fi
    done
}

# Start checking from the base directory
BASE_DIR="packages"
check_directory "$BASE_DIR"

# Output results
if [ ${#error_folders[@]} -eq 0 ]; then
    echo "All $total_folders folders contain the correct publish_to URL."
    exit 0
else
    echo "Errors found in the following folders: ${error_folders[*]}"
    exit 1
fi
exit 0
