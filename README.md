# mTLS Test Suite

A collection of tools for testing mutual TLS (mTLS) authentication.

## mTLS Curl Client Script

The `mtls-curl-client.sh` script provides a convenient way to make HTTP requests with mutual TLS authentication using curl.

### Features

- **Mutual TLS Authentication**: Supports client certificate, private key, and CA certificate
- **Flexible HTTP Methods**: GET, POST, PUT, DELETE, etc.
- **Custom Headers**: Add custom HTTP headers as needed
- **Request Body**: Send data with POST/PUT requests
- **Verbose Mode**: Detailed output for debugging
- **Error Handling**: Validates certificates and provides clear error messages
- **Configurable Timeouts**: Set connection timeout values
- **Output Options**: Save response to file or display to stdout

### Requirements

- `curl` command-line tool
- Client certificate (PEM format)
- Client private key (PEM format)
- CA certificate (PEM format)

### Usage

```bash
./mtls-curl-client.sh [OPTIONS]
```

#### Required Options

- `-u, --url URL` - Target URL for the request
- `-c, --cert CERT` - Path to client certificate file (PEM format)
- `-k, --key KEY` - Path to client private key file (PEM format)
- `-a, --ca CA` - Path to CA certificate file (PEM format)

#### Optional Options

- `-m, --method METHOD` - HTTP method (default: GET)
- `-d, --data DATA` - Request body data (for POST/PUT)
- `-H, --header HEADER` - Additional HTTP header (can be used multiple times)
- `-o, --output FILE` - Write output to file instead of stdout
- `-v, --verbose` - Enable verbose output
- `-i, --include` - Include response headers in output
- `-x, --insecure` - Disable peer certificate verification (not recommended)
- `-t, --timeout SECONDS` - Connection timeout in seconds
- `-h, --help` - Display help message

### Examples

#### Basic GET Request

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/data \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt
```

#### POST Request with JSON Data

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/users \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt \
    -m POST \
    -d '{"name":"John Doe","email":"john@example.com"}' \
    -H "Content-Type: application/json"
```

#### Verbose Mode with Custom Timeout

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/data \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt \
    -v \
    -t 30
```

#### Save Response to File

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/data \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt \
    -o response.json
```

#### Include Response Headers

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/data \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt \
    -i
```

#### Multiple Custom Headers

```bash
./mtls-curl-client.sh \
    -u https://api.example.com/data \
    -c certs/client.crt \
    -k certs/client.key \
    -a certs/ca.crt \
    -H "X-Custom-Header: value1" \
    -H "X-Another-Header: value2"
```

### Certificate Generation

If you need to generate test certificates, you can use OpenSSL:

```bash
# Generate CA private key
openssl genrsa -out ca.key 4096

# Generate CA certificate
openssl req -new -x509 -days 365 -key ca.key -out ca.crt

# Generate client private key
openssl genrsa -out client.key 4096

# Generate client certificate signing request
openssl req -new -key client.key -out client.csr

# Sign client certificate with CA
openssl x509 -req -days 365 -in client.csr -CA ca.crt -CAkey ca.key -set_serial 01 -out client.crt
```

### Exit Codes

- `0` - Success
- `1` - Error (missing parameters, file not found, curl failure, etc.)

### Security Notes

- Always keep your private keys secure and never commit them to version control
- Use the `--insecure` flag only for testing in controlled environments
- Ensure proper file permissions on certificate and key files (e.g., `chmod 600 client.key`)

## License

MIT
