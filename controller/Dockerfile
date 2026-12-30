FROM jenkins/jenkins:lts-jdk21

ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false" \
    CASC_JENKINS_CONFIG=/usr/share/jenkins/casc.yaml

COPY controller/plugins.txt /usr/share/jenkins/plugins.txt
# The default download redirector can pick a very slow mirror, so fetch from the Jenkins archive.
ARG JENKINS_UC_DOWNLOAD_URL=https://archives.jenkins.io/plugins
RUN jenkins-plugin-cli --verbose --plugin-file /usr/share/jenkins/plugins.txt

COPY controller/casc.yaml /usr/share/jenkins/casc.yaml
COPY controller/agent-secrets.groovy /usr/share/jenkins/ref/init.groovy.d/agent-secrets.groovy
COPY Jenkinsfile /usr/share/jenkins/Jenkinsfile

# Mount points for the per-agent secret volumes, writable by the jenkins user.
USER root
RUN mkdir -p /secrets/agent-amd64 /secrets/agent-arm64 && chown -R jenkins:jenkins /secrets
USER jenkins
