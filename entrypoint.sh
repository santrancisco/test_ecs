#!/bin/bash
set -euo pipefail

echo "=========================================="
echo " Skynet ECS Network & Secrets Test"
echo " Started: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "=========================================="
echo ""

# --- 1. Print all environment variables (to verify secret injection) ---
echo "=== ENVIRONMENT VARIABLES ==="
env | sort | grep -v "^_=" || true
echo ""

# --- 2. Test basic internet connectivity ---
echo "=== INTERNET CONNECTIVITY ==="
echo "Testing DNS resolution (google.com)..."
dig +short google.com || echo "FAIL: DNS resolution failed"
echo ""

echo "Testing HTTPS (https://httpbin.org/ip)..."
curl -v --max-time 10 https://httpbin.org/ip 2>&1 || echo "FAIL: internet HTTPS failed"
echo ""

# --- 3. Test custom internet URL (from TEST_INTERNET_URL env var) ---
if [ -n "${TEST_INTERNET_URL:-}" ]; then
    echo "=== CUSTOM INTERNET URL TEST ==="
    echo "URL: ${TEST_INTERNET_URL}"
    curl -v --max-time 10 "${TEST_INTERNET_URL}" 2>&1 || echo "FAIL: custom internet URL failed"
    echo ""
else
    echo "=== CUSTOM INTERNET URL TEST ==="
    echo "SKIPPED: TEST_INTERNET_URL not set"
    echo ""
fi

# --- 4. Test Tailscale connectivity ---
echo "=== TAILSCALE CONNECTIVITY ==="
echo "Checking tailscale0 interface..."
ip addr show tailscale0 2>/dev/null || echo "NOTE: tailscale0 not visible (expected - sidecar owns it but routes work)"
echo ""

echo "Checking Tailscale DNS (MagicDNS)..."
cat /etc/resolv.conf
echo ""

if [ -n "${TEST_TAILSCALE_URL:-}" ]; then
    echo "=== CUSTOM TAILSCALE URL TEST ==="
    echo "URL: ${TEST_TAILSCALE_URL}"
    curl -v --max-time 10 "${TEST_TAILSCALE_URL}" 2>&1 || echo "FAIL: Tailscale URL unreachable"
    echo ""
else
    echo "=== CUSTOM TAILSCALE URL TEST ==="
    echo "SKIPPED: TEST_TAILSCALE_URL not set"
    echo ""
fi

# --- 5. Test Tailscale hostname resolution (if provided) ---
if [ -n "${TEST_TAILSCALE_HOST:-}" ]; then
    echo "=== TAILSCALE HOST RESOLUTION ==="
    echo "Host: ${TEST_TAILSCALE_HOST}"
    dig +short "${TEST_TAILSCALE_HOST}" || echo "FAIL: cannot resolve Tailscale hostname"
    echo ""
fi

# --- 6. Summary ---
echo "=========================================="
echo " Test complete: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "=========================================="
echo ""
echo "To check results: service-logs <service-name>"
echo ""

# Keep container alive for 30 seconds so logs flush
sleep 30
