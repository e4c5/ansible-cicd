# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # Common configuration for all VMs
  config.vm.box = "generic/ubuntu2204"
  config.vm.box_check_update = false

  # Gitea Server
  config.vm.define "gitea" do |gitea|
    gitea.vm.hostname = "gitea-server"
    gitea.vm.network "private_network", ip: "192.168.56.10"
    
    gitea.vm.provider "virtualbox" do |vb|
      vb.name = "cicd-gitea"
      vb.memory = "1024"
      vb.cpus = 1
    end

    gitea.vm.provision "ansible" do |ansible|
      ansible.playbook = "playbooks/gitea.yml"
      ansible.extra_vars = {
        gitea_version: "1.24.7"
      }
    end
  end

  # Jenkins Master
  config.vm.define "jenkins-master" do |master|
    master.vm.hostname = "jenkins-master"
    master.vm.network "private_network", ip: "192.168.56.20"
    
    master.vm.provider "virtualbox" do |vb|
      vb.name = "cicd-jenkins-master"
      vb.memory = "1536"
      vb.cpus = 2
    end

    master.vm.provision "ansible" do |ansible|
      ansible.playbook = "playbooks/jenkins-master.yml"
      ansible.extra_vars = {
        jenkins_version: "2.528.3"
      }
    end
  end

  # Jenkins Slave 1
  config.vm.define "jenkins-slave1" do |slave1|
    slave1.vm.hostname = "jenkins-slave1"
    slave1.vm.network "private_network", ip: "192.168.56.21"
    
    slave1.vm.provider "virtualbox" do |vb|
      vb.name = "cicd-jenkins-slave1"
      vb.memory = "4096"
      vb.cpus = 2
    end

    slave1.vm.provision "ansible" do |ansible|
      ansible.playbook = "playbooks/jenkins-slave.yml"
      ansible.extra_vars = {
        slave_name: "slave1",
        slave_ip: "192.168.56.21"
      }
    end
  end

  # Jenkins Slave 2
  config.vm.define "jenkins-slave2" do |slave2|
    slave2.vm.hostname = "jenkins-slave2"
    slave2.vm.network "private_network", ip: "192.168.56.22"
    
    slave2.vm.provider "virtualbox" do |vb|
      vb.name = "cicd-jenkins-slave2"
      vb.memory = "4096"
      vb.cpus = 2
    end

    slave2.vm.provision "ansible" do |ansible|
      ansible.playbook = "playbooks/jenkins-slave.yml"
      ansible.extra_vars = {
        slave_name: "slave2",
        slave_ip: "192.168.56.22"
      }
    end
  end
end
