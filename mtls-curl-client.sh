#!/bin/bash

#
# mTLS Client Script using curl
# This script performs mutual TLS authentication using curl
#

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
VERBOSE=false
METHOD="GET"
VERIFY_PEER=true
CURL_OPTS=()

# Usage information
usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS]

mTLS Client using curl - Performs mutual TLS authentication

Required Options:
    -u, --url URL              Target URL for the request
    -c, --cert CERT            Path to client certificate file (PEM format)
    -k, --key KEY              Path to client private key file (PEM format)
    -a, --ca CA                Path to CA certificate file (PEM format)

Optional Options:
    -m, --method METHOD        HTTP method (default: GET)
    -d, --data DATA            Request body data (for POST/PUT)
    -H, --header HEADER        Additional HTTP header (can be used multiple times)
    -o, --output FILE          Write output to file instead of stdout
    -v, --verbose              Enable verbose output
    -i, --include              Include response headers in output
    -x, --insecure             Disable peer certificate verification (not recommended)
    -t, --timeout SECONDS      Connection timeout in seconds
    -h, --help                 Display this help message

Examples:
    # Basic GET request
    $(basename "$0") -u https://api.example.com/data \\
        -c client.crt -k client.key -a ca.crt

    # POST request with data
    $(basename "$0") -u https://api.example.com/data \\
        -c client.crt -k client.key -a ca.crt \\
        -m POST -d '{"key":"value"}' \\
        -H "Content-Type: application/json"

    # Verbose mode with custom timeout
    $(basename "$0") -u https://api.example.com/data \\
        -c client.crt -k client.key -a ca.crt \\
        -v -t 30

EOF
    exit 1
}

# Error message
error() {
    echo -e "${RED}ERROR: $1${NC}" >&2
    exit 1
}

# Info message
info() {
    echo -e "${GREEN}INFO: $1${NC}"
}

# Warning message
warn() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -u|--url)
            URL="$2"
            shift 2
            ;;
        -c|--cert)
            CERT="$2"
            shift 2
            ;;
        -k|--key)
            KEY="$2"
            shift 2
            ;;
        -a|--ca)
            CA="$2"
            shift 2
            ;;
        -m|--method)
            METHOD="$2"
            shift 2
            ;;
        -d|--data)
            DATA="$2"
            shift 2
            ;;
        -H|--header)
            CURL_OPTS+=(-H "$2")
            shift 2
            ;;
        -o|--output)
            OUTPUT="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -i|--include)
            CURL_OPTS+=(-i)
            shift
            ;;
        -x|--insecure)
            VERIFY_PEER=false
            shift
            ;;
        -t|--timeout)
            TIMEOUT="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            error "Unknown option: $1\nUse -h or --help for usage information"
            ;;
    esac
done

# Validate required parameters
if [ -z "$URL" ]; then
    error "URL is required. Use -u or --url to specify."
fi

if [ -z "$CERT" ]; then
    error "Client certificate is required. Use -c or --cert to specify."
fi

if [ -z "$KEY" ]; then
    error "Client key is required. Use -k or --key to specify."
fi

if [ -z "$CA" ]; then
    error "CA certificate is required. Use -a or --ca to specify."
fi

# Validate files exist
if [ ! -f "$CERT" ]; then
    error "Certificate file not found: $CERT"
fi

if [ ! -f "$KEY" ]; then
    error "Key file not found: $KEY"
fi

if [ ! -f "$CA" ]; then
    error "CA certificate file not found: $CA"
fi

# Check if curl is available
if ! command -v curl &> /dev/null; then
    error "curl is not installed. Please install curl to use this script."
fi

# Build curl command
CURL_CMD=(curl)

# Add mTLS options
CURL_CMD+=(--cert "$CERT")
CURL_CMD+=(--key "$KEY")
CURL_CMD+=(--cacert "$CA")

# Add verification option
if [ "$VERIFY_PEER" = false ]; then
    warn "Certificate verification is disabled. This is insecure!"
    CURL_CMD+=(--insecure)
fi

# Add method
CURL_CMD+=(-X "$METHOD")

# Add data if provided
if [ -n "$DATA" ]; then
    CURL_CMD+=(--data "$DATA")
fi

# Add timeout if provided
if [ -n "$TIMEOUT" ]; then
    CURL_CMD+=(--connect-timeout "$TIMEOUT")
fi

# Add output file if provided
if [ -n "$OUTPUT" ]; then
    CURL_CMD+=(--output "$OUTPUT")
fi

# Add verbose mode
if [ "$VERBOSE" = true ]; then
    CURL_CMD+=(--verbose)
    info "Running in verbose mode"
fi

# Add any additional curl options
CURL_CMD+=("${CURL_OPTS[@]}")

# Add URL (must be last)
CURL_CMD+=("$URL")

# Display command if verbose
if [ "$VERBOSE" = true ]; then
    info "Executing: ${CURL_CMD[*]}"
    echo ""
fi

# Execute curl command
"${CURL_CMD[@]}"
CURL_EXIT_CODE=$?

# Check result
if [ $CURL_EXIT_CODE -eq 0 ]; then
    if [ "$VERBOSE" = true ]; then
        echo ""
        info "Request completed successfully"
    fi
    exit 0
else
    echo ""
    error "curl command failed with exit code: $CURL_EXIT_CODE"
fi
