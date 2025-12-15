# CI/CD Infrastructure with Gitea and Jenkins

Complete CI/CD pipeline infrastructure using Vagrant, featuring Gitea for source control and Jenkins for builds with distributed slave architecture.

## 🏗️ Architecture

```mermaid
graph TB
    subgraph "CI/CD Infrastructure - 10.5GB RAM"
        gitea[Gitea Server<br/>192.168.56.10:3000<br/>1GB RAM]
        master[Jenkins Master<br/>192.168.56.20:8080<br/>1.5GB RAM]
        slave1[Jenkins Slave 1<br/>192.168.56.21<br/>4GB RAM<br/>Buildah]
        slave2[Jenkins Slave 2<br/>192.168.56.22<br/>4GB RAM<br/>Buildah]
    end
    
    gitea -->|Webhook| master
    master -->|SSH Build| slave1
    master -->|SSH Build| slave2
    gitea -.->|Git Clone| slave1
    gitea -.->|Git Clone| slave2
    
    host[Your Machine] -->|HTTP :3000| gitea
    host -->|HTTP :8080| master
```

## 📋 Prerequisites

- **Vagrant** 2.3.0+ ([Download](https://www.vagrantup.com/downloads))
- **Hypervisor**: VirtualBox 6.1+ OR libvirt (Vagrant auto-detects available provider)
- **Ansible** 2.9+ (`sudo apt install ansible`)
- **System RAM**: Minimum 11GB (10.5GB for VMs + 512MB host)

> [!NOTE]
> This infrastructure works with both VirtualBox and libvirt providers. The Vagrantfile uses `generic/ubuntu2204` box which supports both.

## 🚀 Quick Start

```bash
# Clone or navigate to this directory
cd cicd

# Run automated setup (checks prerequisites and provisions all VMs)
./scripts/setup.sh

# Wait 15-30 minutes for provisioning...
```

## 📦 What Gets Installed

### Gitea Server (192.168.56.10)
- **Gitea v1.24.7** - Native binary installation
- SQLite database
- Systemd service for auto-start
- Webhook support for Jenkins

### Jenkins Master (192.168.56.20)
- **Jenkins v2.528.3 LTS**
- Java 17 (OpenJDK)
- Plugins (install manually via UI):
  - Git & Gitea integration
  - SSH Slaves
  - Pipeline (workflow-aggregator)
  - Credentials binding
- Admin credentials: `admin / admin123`

> [!WARNING]
> Plugin auto-installation via CLI may fail due to auth issues. Install plugins manually via Jenkins UI: Manage Jenkins → Plugins

### Jenkins Slaves (192.168.56.21-22)
- **Buildah** for rootless container builds
- Java 17 (OpenJDK)
- Git
- SSH connectivity to master
- 4GB RAM each for container builds

## 🔐 Access Information

| Service | URL | Credentials |
|---------|-----|-------------|
| Gitea | http://192.168.56.10:3000 | Create on first access |
| Jenkins | http://192.168.56.20:8080 | admin / admin123 |

## 📝 Usage Guide

### 1. Setup Gitea

```bash
# Access Gitea using the VM's IP address
open http://192.168.56.10:3000

# Complete initial setup:
# - Database: SQLite (pre-configured)
# - Domain: 192.168.56.10
# - Create admin account
```

### 2. Create Repository in Gitea

```bash
# Create a new repository via Gitea UI
# Example: "demo-app"
```

### 3. Configure Jenkins

```bash
# Access Jenkins using the VM's IP address
open http://192.168.56.20:8080

# Login with admin/admin123

# Verify slave nodes are online:
# Manage Jenkins > Nodes
# You should see slave1 and slave2
```

### 4. Create Jenkins Pipeline

Create a new Pipeline job:

```groovy
pipeline {
    agent { label 'buildah' }
    
    stages {
        stage('Clone') {
            steps {
                git url: 'http://192.168.56.10:3000/your-user/demo-app.git'
            }
        }
        
        stage('Build Container') {
            steps {
                sh '''
                    buildah bud -t demo-app:latest .
                    buildah images
                '''
            }
        }
    }
}
```

### 5. Setup Gitea Webhook

In your Gitea repository:
1. Go to Settings > Webhooks
2. Add Webhook > Gitea
3. Target URL: `http://192.168.56.20:8080/gitea-webhook/post`
4. Trigger: Push events

## 🛠️ Manual Operations

### Start Individual VMs

```bash
vagrant up gitea            # Start Gitea only
vagrant up jenkins-master   # Start Jenkins master only
vagrant up jenkins-slave1   # Start slave 1
vagrant up jenkins-slave2   # Start slave 2
```

### Check VM Status

```bash
vagrant status
```

### SSH into VMs

```bash
vagrant ssh gitea
vagrant ssh jenkins-master
vagrant ssh jenkins-slave1
vagrant ssh jenkins-slave2
```

### Restart VMs

```bash
vagrant reload [vm-name]
```

### Register Slaves Manually

If slaves don't auto-register:

```bash
./scripts/register-slaves.sh
```

## 🗑️ Teardown

```bash
# Destroy all VMs and clean up
./scripts/teardown.sh
```

## 🔧 Troubleshooting

### Slaves Not Connecting

1. Verify SSH key is configured:
```bash
vagrant ssh jenkins-master
sudo cat ~jenkins/.ssh/id_rsa.pub
```

2. Check slave SSH access:
```bash
# From Jenkins master VM
sudo su - jenkins
ssh jenkins@192.168.56.21 
ssh jenkins@192.168.56.22
```

3. Manually register slaves: Run `./scripts/register-slaves.sh` from your host machine

### Buildah Issues

Test buildah on slave:
```bash
vagrant ssh jenkins-slave1
sudo su - jenkins
buildah --version
buildah bud --help
```

### Gitea Not Starting

Check service status:
```bash
vagrant ssh gitea
sudo systemctl status gitea
sudo journalctl -u gitea -n 50
```

### Jenkins Plugins Not Installing

Manually install via UI:
1. Manage Jenkins > Plugins
2. Search and install: Git, SSH Slaves, Pipeline, Gitea

## 📂 Project Structure

```
cicd/
├── Vagrantfile                      # Main VM definitions
├── ansible.cfg                      # Ansible configuration
├── playbooks/
│   ├── gitea.yml                   # Gitea installation
│   ├── jenkins-master.yml          # Jenkins master setup
│   └── jenkins-slave.yml           # Jenkins slave setup
├── templates/
│   ├── gitea-app.ini.j2            # Gitea configuration
│   ├── gitea.service.j2            # Gitea systemd service
│   └── basic-security.groovy.j2    # Jenkins admin setup
└── scripts/
    ├── setup.sh                     # Automated setup
    ├── teardown.sh                  # Cleanup script
    └── register-slaves.sh           # Manual slave registration
```

## 🎯 Example: Building Container Images

1. Create a `Containerfile` in your Gitea repo:

```dockerfile
FROM alpine:latest
RUN apk add --no-cache curl
CMD ["sh"]
```

2. Create Jenkins pipeline:

```groovy
pipeline {
    agent { label 'buildah' }
    stages {
        stage('Build') {
            steps {
                sh 'buildah bud -t myapp:${BUILD_NUMBER} .'
            }
        }
        stage('Push') {
            steps {
                sh '''
                    buildah push myapp:${BUILD_NUMBER} \
                        docker://registry.example.com/myapp:${BUILD_NUMBER}
                '''
            }
        }
    }
}
```

3. Push to Gitea - webhook triggers automatic build!

## 📝 Deployment Notes

### Actual Deployment Time
- **Total Time**: 40-50 minutes (including provisioning all 4 VMs)
- **VM Boot**: ~5 minutes
- **Gitea Setup**: ~3 minutes  
- **Jenkins Master**: ~8 minutes
- **Each Slave**: ~15 minutes (buildah installation)

### Provider Auto-Detection
Vagrant automatically detects your hypervisor:
- If you have **libvirt** installed → uses libvirt provider
- If you have **VirtualBox** installed → uses VirtualBox provider
- The `generic/ubuntu2204` box works with both

### Post-Deployment Manual Steps
1. **Jenkins Plugins**: Install via UI (Manage Jenkins → Plugins → Available)
   - Git
   - SSH Slaves  
   - Pipeline
   - Gitea (optional)

2. **Slave Registration**: May need manual configuration
   - Go to Jenkins → Manage Jenkins → Nodes
   - Add New Node for each slave
   - Configure SSH credentials using the generated key

3. **Gitea Initial Setup**: Complete wizard on first access
   - Admin account creation
   - Confirm database settings (SQLite pre-configured)

### Known Issues
- **Jenkins CLI Auth**: Plugin installation via CLI fails with 401 errors (expected - use UI instead)
- **Network IPs**: VMs use libvirt's default network internally, static IPs for services as documented
- **First Boot**: May take longer as packages are downloaded and installed

## 🔒 Security Notes

- Default passwords are **insecure** - change them in production
- VMs use private network (192.168.56.x) - not exposed to internet
- Buildah runs rootless for security
- SSH keys auto-generated for slave communication

## 📊 Resource Usage

| VM | RAM | CPU | Disk |
|----|-----|-----|------|
| Gitea | 1GB | 1 | ~2GB |
| Jenkins Master | 1.5GB | 2 | ~5GB |
| Slave 1 | 4GB | 2 | ~10GB |
| Slave 2 | 4GB | 2 | ~10GB |
| **Total** | **10.5GB** | **7** | **~27GB** |

## 🤝 Contributing

Improvements welcome! Areas for enhancement:
- Add Nginx reverse proxy
- Implement TLS/SSL
- Add monitoring (Prometheus/Grafana)
- Integrate artifact storage (Nexus/Artifactory)

## 📄 License

MIT License - Use freely for learning and development.

---

**Built with** ❤️ **using Vagrant, Ansible, Gitea, and Jenkins**
