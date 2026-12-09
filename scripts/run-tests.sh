#!/bin/sh
echo "BACKEND TESTS"
cd /app
python3 -m pytest tests/ -v --tb=short
backend_rc=$?

echo "FRONTEND TESTS"
cd /app/frontend
CI=true npm test -- --watchAll=false
frontend_rc=$?

echo "SUMMARY"
echo "Backend  exit code: $backend_rc"
echo "Frontend exit code: $frontend_rc"

if [ "$backend_rc" -ne 0 ] || [ "$frontend_rc" -ne 0 ]; then
    echo "RESULT: FAILED"
    exit 1
fi
echo "RESULT: PASSED"
exit 0