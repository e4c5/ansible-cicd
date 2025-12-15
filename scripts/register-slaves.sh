#!/bin/bash
# Script to manually register Jenkins slaves with the master
# Run this if automatic registration didn't work during provisioning

JENKINS_URL="http://192.168.56.20:8080"
JENKINS_USER="admin"
JENKINS_PASSWORD="admin123"

echo "======================================"
echo "Jenkins Slave Registration"
echo "======================================"
echo ""

# Function to create a slave node via Jenkins CLI
register_slave() {
    local slave_name=$1
    local slave_ip=$2
    local slave_home="/home/jenkins"

    echo "Registering ${slave_name} (${slave_ip})..."

    # Create node configuration XML
    cat > /tmp/${slave_name}.xml <<EOF
<slave>
  <name>${slave_name}</name>
  <description>Jenkins Build Slave ${slave_name}</description>
  <remoteFS>${slave_home}</remoteFS>
  <numExecutors>2</numExecutors>
  <mode>NORMAL</mode>
  <retentionStrategy class="hudson.slaves.RetentionStrategy\$Always"/>
  <launcher class="hudson.plugins.sshslaves.SSHLauncher" plugin="ssh-slaves">
    <host>${slave_ip}</host>
    <port>22</port>
    <credentialsId>jenkins-ssh-key</credentialsId>
    <maxNumRetries>0</maxNumRetries>
    <retryWaitTime>0</retryWaitTime>
    <sshHostKeyVerificationStrategy class="hudson.plugins.sshslaves.verifiers.NonVerifyingKeyVerificationStrategy"/>
  </launcher>
  <label>${slave_name} buildah container-build</label>
</slave>
EOF

    # Register node using Jenkins API
    curl -X POST "${JENKINS_URL}/computer/doCreateItem" \
        --user "${JENKINS_USER}:${JENKINS_PASSWORD}" \
        --data-urlencode "name=${slave_name}" \
        --data-urlencode "type=hudson.slaves.DumbSlave" \
        --form "json=@/tmp/${slave_name}.xml"

    echo "✓ ${slave_name} registered"
}

echo "Note: You may need to manually add SSH credentials in Jenkins first."
echo ""
echo "1. Go to Jenkins > Manage Jenkins > Credentials"
echo "2. Add SSH Username with private key"
echo "3. ID: jenkins-ssh-key"
echo "4. Username: jenkins"
echo "5. Private Key: Enter directly (from /var/lib/jenkins/.ssh/id_rsa on master)"
echo ""
read -p "Press enter when credentials are configured..."

register_slave "slave1" "192.168.56.21"
register_slave "slave2" "192.168.56.22"

echo ""
echo "======================================"
echo "Slave Registration Complete!"
echo "======================================"
echo ""
echo "Check Jenkins > Manage Jenkins > Nodes to verify slave status"
echo ""
