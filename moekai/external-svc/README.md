# External Service

Seamlessly connect external services to your Kubernetes environment.

## Prerequisites

> [!NOTE]  
> You may refer to [Orked](https://github.com/irfanhakim-as/orked) for help with setting up a Kubernetes cluster that meets all the following prerequisites.

- Kubernetes 1.19+
- Helm 3.2.0+

---

## Preflight checklist

> [!IMPORTANT]  
> The following items are required to be set up prior to installing this chart.

**This section does not apply to this chart.**

---

## Recommended configurations

> [!NOTE]  
> The following configuration recommendations might not be the default settings for this chart but are **highly recommended**. Please carefully consider them before configuring your installation.

### Applying rules and policies to specific paths

With `httpRoute.enabled`, use `extraRoutes` on a domain to give specific paths their own rules and policies (e.g. to allow an admin page from a local network only):

```yaml
httpRoute:
  enabled: true
  domains:
    - name: "mysvc.example.com"
      port: "mysvc"
      extraRoutes:
        - name: "admin"
          matches:
            - path:
                type: "PathPrefix"
                value: "/admin"
          securityPolicy:
            authorization:
              defaultAction: "Deny"
              rules:
                - action: "Allow"
                  principal:
                    clientCIDRs:
                      - "192.168.0.0/16"
```

The `securityPolicy` and `backendTrafficPolicy` settings require [Envoy Gateway](https://gateway.envoyproxy.io). Every extra route requires a `name` and `matches`. Policies set on `httpRoute` or on a domain do not apply to extra routes, so repeat any that they also need. Use `extraRules` on a domain to add matches and filters to its main HTTPRoute.

---

## Application configurations

> [!NOTE]  
> The following configurations are expected or recommended to be set up from within the application after completing the installation.

**This section does not apply to this chart.**

---

## How to add the chart repo

1. Add the repo to your local helm client:

    ```sh
    helm repo add moekai https://charts.moekai.com
    ```

2. Update the repo to retrieve the latest versions of the packages:

    ```sh
    helm repo update
    ```

---

## How to install or upgrade a chart release

1. Get the values file of the External Service chart or an existing installation (release).

    Get the latest External Service chart values file for a new installation:

    ```sh
    helm show values moekai/external-svc > values.yaml
    ```

    Alternatively, get the values file of an existing External Service release:

    ```sh
    helm get values ${releaseName} --namespace ${namespace} > values.yaml
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Edit your External Service values file with the intended configurations:

    ```sh
    nano values.yaml
    ```

    Pay extra attention to the descriptions and sample values provided in the chart values file.

3. Install a new release for External Service or upgrade an existing External Service release:

    ```sh
    helm upgrade --install ${releaseName} moekai/external-svc --namespace ${namespace} --create-namespace --values values.yaml --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

4. Verify that your External Service release has been installed:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return the release information if the release has been installed.

---

## How to uninstall a chart release

> [!CAUTION]  
> Uninstalling a release will irreversibly delete all the resources associated with the release, including any persistent data.

1. Uninstall the desired release:

    ```sh
    helm uninstall ${releaseName} --namespace ${namespace} --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Verify that the release has been uninstalled:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return nothing if the release has been uninstalled.

---

## Chart configurations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| httpRoute.annotations | object | `{}` | Annotations to be applied to every HTTPRoute. |
| httpRoute.backendTLS | list | `[]` | TLS configurations for services serving HTTPS that are verified using a CA certificate. Items: `.service`, `.hostname`, `.caCertificate`, `.validation`. |
| httpRoute.backendTrafficPolicy | object | `{}` | Additional BackendTrafficPolicy spec to be applied to the HTTPRoute of each external service. |
| httpRoute.domains | list | `[]` | Domain configurations. Items: `.name`, `.port`, `.www`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| httpRoute.enabled | bool | `false` | Specifies whether HTTPRoute should be enabled for hosting External Service services. |
| httpRoute.gatewayName | string | `""` | The name of the Gateway that the HTTPRoute resources are attached to. Default: `"envoy-gateway"`. |
| httpRoute.gatewayNamespace | string | `""` | The namespace of the Gateway that the HTTPRoute resources are attached to. Default: `"envoy-gateway-system"`. |
| httpRoute.sectionName | string | `""` | The name of the Gateway listener that the HTTPRoute resources are attached to. |
| httpRoute.securityPolicy | object | `{}` | Additional SecurityPolicy spec to be applied to the HTTPRoute of each external service. |
| ingress.clusterIssuer | string | `""` | The name of the cluster issuer for Ingress. Default: `"letsencrypt-dns-prod"`. |
| ingress.customAnnotations | list | `[]` | Additional configuration annotations to be added to the Ingress resource of each external service. Items: `.prefix`, `.name`, `.value`. |
| ingress.domains | list | `[]` | Domain configurations. Items: `.name`, `.port`, `.tls`, `.www`, `.customAnnotations`. |
| ingress.enabled | bool | `false` | Specifies whether Ingress should be enabled for hosting External Service services. |
| services | list | `[]` | Service configurations. Items: `.host`, `.name`, `.nodePort`, `.port`, `.targetPort`, `.type`. |