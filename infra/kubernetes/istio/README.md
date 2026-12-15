# Private ingress with Istio

Cloudflare checks the Gateway policy for each connection over WARP.
The private hostname route directs allowed connections to the tunnel.
Inside the cluster, CoreDNS resolves the private hostname to the Istio Gateway.
The Gateway terminates TLS and uses the project's `HTTPRoute` to select a Service.

```mermaid
sequenceDiagram
    participant D as Enrolled WARP device
    participant E as Cloudflare Zero Trust
    box Kubernetes
        participant C as cloudflared
        participant G as Private Gateway
        participant S as Private service
    end

    C->>E: Open outbound tunnel
    D->>E: Resolve the private hostname through WARP
    E-->>D: Return a Gateway routing IP
    D->>E: Connect over WARP
    E->>E: Check the Gateway policy
    E->>C: Forward through the private hostname route
    C->>C: Resolve the hostname to the Gateway's ClusterIP
    C->>G: Forward the HTTPS connection
    G->>S: Terminate TLS and match the HTTPRoute
    S-->>G: Response
    G-->>C: Response
    C-->>E: Response over the tunnel
    E-->>D: Response over WARP
```
