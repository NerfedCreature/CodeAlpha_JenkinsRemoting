// Writes each inbound agent's connection secret to that agent's own volume,
// so no secret is copied by hand or stored in the project.
import hudson.slaves.SlaveComputer
import jenkins.model.Jenkins

Jenkins.get().computers.findAll { it instanceof SlaveComputer }.each { computer ->
    def dir = new File("/secrets/${computer.name}")
    if (dir.isDirectory()) {
        new File(dir, 'secret').text = computer.jnlpMac
    }
}
