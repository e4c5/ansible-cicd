#!/bin/bash
set -e

echo "======================================"
echo "CI/CD Infrastructure Teardown"
echo "======================================"
echo ""

read -p "This will destroy all VMs and their data. Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Teardown cancelled."
    exit 0
fi

echo ""
echo "Destroying all VMs..."

vagrant destroy -f

echo ""
echo "======================================"
echo "Teardown Complete!"
echo "======================================"
echo ""
echo "All VMs have been destroyed."
echo "To recreate the infrastructure, run: ./scripts/setup.sh"
echo ""
