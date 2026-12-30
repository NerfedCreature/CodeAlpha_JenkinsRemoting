pipeline {
    agent none
    options {
        timeout(time: 15, unit: 'MINUTES')
    }
    stages {
        stage('Architectures') {
            parallel {
                stage('amd64') {
                    agent { label 'amd64' }
                    steps {
                        sh 'echo "node=$NODE_NAME arch=$(uname -m)"'
                        sh 'test "$(uname -m)" = x86_64'
                        writeFile file: 'from-amd64.txt', text: "built on ${env.NODE_NAME}\n"
                        stash name: 'amd64-out', includes: 'from-amd64.txt'
                    }
                }
                stage('arm64') {
                    agent { label 'arm64' }
                    steps {
                        sh 'echo "node=$NODE_NAME arch=$(uname -m)"'
                        sh 'test "$(uname -m)" = aarch64'
                    }
                }
            }
        }
        stage('File transfer over Remoting') {
            agent { label 'arm64' }
            steps {
                unstash 'amd64-out'
                sh 'cat from-amd64.txt'
            }
        }
        stage('Load distribution') {
            steps {
                script {
                    // Six tasks, four executors: Jenkins spreads them and queues the rest.
                    // A plain loop: collectEntries leaves state that the pipeline cannot save.
                    def tasks = [:]
                    for (int i = 1; i <= 6; i++) {
                        def id = i // each closure needs its own copy
                        tasks['task-' + id] = {
                            node('linux') {
                                sh "echo task ${id} ran on \$NODE_NAME; sleep 10"
                            }
                        }
                    }
                    parallel tasks
                }
            }
        }
        stage('Isolation') {
            agent { label 'amd64' }
            steps {
                sh '''
                    if [ "$(id -u)" = 0 ]; then echo "FAIL: running as root"; exit 1; fi
                    if getent hosts agent-arm64; then echo "FAIL: can see other agent"; exit 1; fi
                    if curl -fsS -m 5 -o /dev/null https://www.jenkins.io; then echo "FAIL: has internet"; exit 1; fi
                    if [ -e /var/jenkins_home ]; then echo "FAIL: can see controller home"; exit 1; fi
                    echo "isolation checks passed"
                '''
            }
        }
    }
}
