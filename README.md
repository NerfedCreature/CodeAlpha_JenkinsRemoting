# Jenkins Remoting lab

A Jenkins controller and two inbound agents (x64 and ARM64), run with Docker Compose.

## Run

Requires Docker Desktop, running.

```powershell
.\setup.ps1
```

```powershell
.\verify.ps1
```

Open http://localhost:8080 and sign in as `admin`. The password is in `.env`.

## How each objective is met

| Objective | Implementation |
|---|---|
| Jenkins Remoting | Agents run `agent.jar` (the Remoting library) and dial in to the controller on port 50000. |
| Secure load distribution | TLS-encrypted `JNLP4-connect` protocol, one secret per agent. The `Load distribution` stage runs six tasks across four executors. |
| Various architectures | `agent-amd64` and `agent-arm64` (QEMU emulation), selected by label. |
| Node isolation | Controller has 0 executors. Each agent has its own internal network, runs as non-root and has no Linux capabilities. |
| Remote execution | The `remoting-demo` pipeline runs every step on an agent and moves a file between agents with `stash` / `unstash`. |

## Limits

- The web UI is plain HTTP, bound to `127.0.0.1` only. Put HTTPS in front before exposing it.
- A build can read its own agent's secret, because both run as the same user.
- Containers on one PC stand in for separate machines.

## Add a real remote machine

1. In `docker-compose.yml`, publish `8080:8080` and `50000:50000` for the controller. Do this only on a trusted network, or behind HTTPS.
2. Add a node with its own name and label to `controller/casc.yaml`. Set `unclassified.location.url` to the controller's address.
3. Run `.\setup.ps1`.
4. Open the node's page in Jenkins. It shows the commands to download `agent.jar` and connect. The remote machine needs Java 21.

## Reset

This deletes all Jenkins data, including build history.

```powershell
docker compose down -v
```
