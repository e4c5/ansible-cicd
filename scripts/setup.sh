#!/bin/bash
set -e

echo "======================================"
echo "CI/CD Infrastructure Setup Script"
echo "======================================"
echo ""

# Check prerequisites
echo "Checking prerequisites..."

# Check Vagrant
if ! command -v vagrant &> /dev/null; then
    echo "ERROR: Vagrant is not installed. Please install Vagrant first."
    echo "Visit: https://www.vagrantup.com/downloads"
    exit 1
fi
echo "✓ Vagrant found: $(vagrant --version)"

# Check VirtualBox
if ! command -v vboxmanage &> /dev/null; then
    echo "ERROR: VirtualBox is not installed. Please install VirtualBox first."
    echo "Visit: https://www.virtualbox.org/wiki/Downloads"
    exit 1
fi
echo "✓ VirtualBox found: $(vboxmanage --version)"

# Check Ansible
if ! command -v ansible &> /dev/null; then
    echo "ERROR: Ansible is not installed. Please install Ansible first."
    echo "Run: sudo apt install ansible (Ubuntu/Debian)"
    echo "Or visit: https://docs.ansible.com/ansible/latest/installation_guide/index.html"
    exit 1
fi
echo "✓ Ansible found: $(ansible --version | head -n1)"

echo ""
echo "All prerequisites met!"
echo ""

# Check available memory
total_ram=$(free -g | awk '/^Mem:/{print $2}')
echo "System RAM: ${total_ram}GB (10.5GB required for all VMs)"
if [ "$total_ram" -lt 11 ]; then
    echo "WARNING: You may not have enough RAM to run all VMs simultaneously."
    echo "Consider starting VMs individually or increasing system RAM."
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo "Starting Vagrant provisioning..."
echo "This will take 15-30 minutes depending on your internet connection."
echo ""

# Start all VMs
vagrant up

echo ""
echo "======================================"
echo "Setup Complete!"
echo "======================================"
echo ""
echo "Access Information:"
echo "-------------------"
echo "Gitea:          http://192.168.56.10:3000"
echo "Jenkins Master: http://192.168.56.20:8080"
echo ""
echo "Jenkins Credentials:"
echo "  Username: admin"
echo "  Password: admin123"
echo ""
echo "Next Steps:"
echo "1. Access Gitea and complete initial setup"
echo "2. Create a test repository in Gitea"
echo "3. Access Jenkins and configure slave nodes"
echo "4. Create a Jenkins job to pull from Gitea"
echo ""
echo "For manual slave registration, run: ./scripts/register-slaves.sh"
echo "To teardown all VMs, run: ./scripts/teardown.sh"
echo ""
