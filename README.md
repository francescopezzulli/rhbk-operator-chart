# RHBK 26.4 Helm Chart

Deploy Red Hat Build of Keycloak (RHBK) 26.4 on OpenShift using the Keycloak Operator.

## Prerequisites

1. An OpenShift (OCP) cluster up and running
2. `helm` CLI installed
3. `openssl` CLI installed
4. The RHBK Operator (keycloak-operator) installed on the cluster:
   ```bash
   # Verify the operator is available
   oc get csv -n openshift-operators | grep keycloak
   ```
5. Target namespace created:
   ```bash
   oc new-project helm-demo
   ```

## 1. Generate a self-signed certificate

Create a Certificate Authority (CA):

```bash
openssl req -x509 -nodes -newkey rsa:4096 \
  -keyout ca.key -out ca.crt -days 365 \
  -subj "/C=IT/ST=SomeState/L=SomeCity/O=FakeCA/OU=IT Department/CN=FakeCA"
```

Create a private key and Certificate Signing Request (CSR):

```bash
openssl req -nodes -newkey rsa:2048 \
  -keyout unique.key -out unique.csr \
  -subj "/C=IT/ST=Rome/L=Rome/O=MyOrganization/OU=IT Department/CN=sso-demo.apps-crc.testing"
```

Create the extension file (`unique.ext`):

```ini
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = sso-demo.apps-crc.com
DNS.2 = admin-demo.apps-crc.internal
```

Sign the certificate with the CA:

```bash
openssl x509 -req -in unique.csr \
  -CA ca.crt -CAkey ca.key -CAcreateserial \
  -out unique.crt -days 365 \
  -extfile unique.ext
```

Move the generated files into the `resources/` directory:

```bash
mv unique.crt unique.key unique.csr unique.ext resources/
```

## 2. Preview the chart

```bash
helm template demo rhbk-operator-chart \
  --namespace helm-demo \
  --set-file tls.crt=resources/unique.crt \
  --set-file tls.key=resources/unique.key
```

## 3. Install the chart

```bash
helm install demo rhbk-operator-chart \
  --namespace helm-demo \
  --set-file tls.crt=resources/unique.crt \
  --set-file tls.key=resources/unique.key
```

## 4. Verify the deployment

```bash
# Check all resources
oc get all -n helm-demo

# Check the Keycloak CR status
oc get keycloak -n helm-demo

# Check the Helm release
helm list -n helm-demo
```

## 5. Upgrade the release (faulty example)

```bash
helm upgrade demo rhbk-operator-chart \
  --namespace helm-demo \
  --reuse-values \
  --set keycloak.hostname='$$$'
```

## 6. Rollback to previous release

```bash
# Check release history
helm history demo --namespace helm-demo

# Rollback to revision 1
helm rollback demo 1 --namespace helm-demo
```

## 7. Uninstall

```bash
helm uninstall demo --namespace helm-demo
```
