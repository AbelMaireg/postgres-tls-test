#!/bin/bash
set -e

mkdir -p ssl
cd ssl

# ---------------------------
# 1. Create CA
# ---------------------------
openssl genrsa -out ca.key 4096

openssl req -x509 -new -key ca.key \
    -days 365 \
    -out ca.crt \
    -subj "/CN=postgres-ca"

# ---------------------------
# 2. Create Server Certificate
# ---------------------------
openssl genrsa -out server.key 4096
chmod 600 server.key

cat >server.cnf <<EOF
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
CN = localhost

[v3_req]
subjectAltName = @alt_names

[alt_names]
DNS.1 = localhost
DNS.2 = postgres
EOF

openssl req -new -key server.key \
    -out server.csr \
    -config server.cnf

openssl x509 -req -in server.csr \
    -CA ca.crt -CAkey ca.key -CAcreateserial \
    -out server.crt \
    -days 365 \
    -extensions v3_req \
    -extfile server.cnf

# ---------------------------
# 3. Create Client Certificate
# ---------------------------
openssl genrsa -out client.key 4096
chmod 600 client.key

openssl req -new -key client.key \
    -out client.csr \
    -subj "/CN=db_user"

openssl x509 -req -in client.csr \
    -CA ca.crt -CAkey ca.key -CAcreateserial \
    -out client.crt \
    -days 365

echo "Certificates created successfully"
