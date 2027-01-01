# Kambista DevOps Challenge

👋 Somos **Kambista** y estamos en la búsqueda de un nuevo miembro para nuestro equipo de tech que nos ayude a seguir ofreciendo la mejor experiencia de cambio. Para esto hemos preparado un reto técnico que consiste en **contenerizar, desplegar y diagnosticar** una API.

Te entregamos la API ya programada: no tienes que modificar su código.

## 📂 Estructura del repositorio

| Ruta | Contenido |
| --- | --- |
| `src/` | API de reportes |
| `test/` | Pruebas de la API |
| `api-application/` | Colección de Bruno para probar los endpoints |
| `.dist.env` | Ejemplo de variables de entorno |
| Rama `broken-deployment` | Manifiestos para la parte de troubleshooting |

## 🧰 Herramientas a usar

| Para | Herramienta |
| --- | --- |
| Aplicación | Node.js 24 · Express · MongoDB |
| Contenedores | Docker |
| Orquestación | Kubernetes (kind o Minikube) |
| CI/CD | GitHub Actions · Skaffold |
| Automatización | Bash |
| Nube (bonus) | GCP: Artifact Registry, GKE y Cloud Storage |
| Observabilidad (bonus) | Datadog; como alternativa, Prometheus y Grafana |

## ▶️ Cómo ejecutar la API

Necesitas una instancia de MongoDB (un contenedor o MongoDB Atlas).

```bash
npm ci
cp .dist.env .env
npm start
```

Para las pruebas y el lint:

```bash
npm test
npm run lint
```

## 🌐 API

| Endpoint | Qué hace |
| --- | --- |
| `GET /health` | Indica que el proceso está vivo |
| `GET /ready` | Indica que la conexión con MongoDB funciona |
| `POST /reports` | Genera un reporte y lo guarda en disco local o en Cloud Storage |

Ejemplo de body para `POST /reports`:

```json
{
  "title": "Reporte de prueba",
  "description": "Ejemplo de reporte"
}
```

## ⚙️ Variables de entorno

| Variable | Uso |
| --- | --- |
| `PORT` | Puerto de la API |
| `MONGODB_URI` | Conexión a MongoDB |
| `APP_ENV` | Nombre del ambiente |
| `REPORTS_BUCKET` | Bucket de Cloud Storage (opcional) |

## 🗺️ Dónde se ejecuta cada parte

La parte obligatoria no necesita una cuenta de nube. Algunos puntos del bonus sí, con tu propia cuenta y posibles costos.

MongoDB debe correr dentro del clúster, tanto en el local como en el del workflow; no necesitas MongoDB Atlas.

| Parte | Dónde |
| --- | --- |
| Docker, Kubernetes y troubleshooting | En tu máquina (kind o Minikube) |
| Workflow de despliegue | En GitHub Actions, sobre un clúster kind temporal |
| Imagen publicada | De preferencia Artifact Registry de GCP (bonus); si no tienes cuenta, GitHub Container Registry |
| Ambientes `qa` y `production` | Simulados dentro del workflow |

## 🚀 Requerimientos

1. **Docker:** crea la imagen de la API aplicando buenas prácticas y ejecútala localmente.
2. **Kubernetes:** Namespace, Deployment, Service y ConfigMap, preparados para mantener la API disponible y saludable.
3. **Workflow de despliegue reutilizable:** con `workflow_call`, recibe `service_name` y `environment` (`qa` o `production`) y falla si el ambiente no es válido.
4. **Disparadores:** QA se despliega con cada push a `feature/**` y `fix/**`; producción, con cada push a `main`. Ambos se pueden lanzar a mano.
5. **Etapas:** construir la imagen y publicarla de preferencia en Artifact Registry (o en GitHub Container Registry), generar y validar los manifiestos con Skaffold, desplegar en un clúster kind creado dentro del workflow y verificar el rollout.
6. **Versionado:** cada imagen publicada lleva una versión incremental (`v1`, `v2`, `v3`…). No se usa `latest`.
7. **Rollback:** explica o automatiza cómo volver a una versión anterior, en tu clúster local o redesplegando desde el workflow una versión ya publicada.
8. **Scripting:** al menos un script en Bash para automatizar una tarea del despliegue.
9. **Observabilidad:** explica cómo revisar logs, eventos y el estado de pods y deployments.

## 🚨 Troubleshooting

La rama `broken-deployment` tiene manifiestos con errores intencionales dentro de la carpeta `broken-deployment/`. Tráelos a tu rama:

```bash
git checkout origin/broken-deployment -- broken-deployment
```

Aplícalos con tu imagen en tu clúster local y corrígelos. **Se considera resuelto cuando todos los pods están listos y `GET /ready` responde 200 a través del Service.**

Sube los manifiestos corregidos a tu rama y, para cada error, documenta en **Mi solución**:

- El síntoma.
- Los comandos que usaste.
- La causa.
- La corrección.

## 📤 Instrucciones de entrega

1. Haz **fork** del repositorio [challenge-devOps](https://github.com/kambista/challenge-devOps). Desmarca la opción **Copy the main branch only** para que incluya todas las ramas.
2. Clona tu fork:

   ```bash
   git clone git@github.com:USERNAME/challenge-devOps.git
   ```

3. En tu fork, entra a la pestaña **Actions** y habilita los workflows.
4. Crea una rama con tu nombre:

   ```bash
   git checkout -b feature/nombre-apellido
   ```

5. Desarrolla tu solución y documenta en este `README.md`, en una sección **Mi solución**: arquitectura, cómo ejecutar y desplegar, problemas comunes y troubleshooting.
6. Realiza commits con mensajes semánticos.
7. Integra tu rama en el `main` de tu fork para demostrar el despliegue a producción.
8. Crea un **Pull Request** hacia `main` de `kambista/challenge-devOps`, incluye los enlaces a las ejecuciones de QA y producción y notifica a talentohumano@kambista.com.

Tienes **5 días calendario** para completar la prueba desde que la recibes. En la siguiente etapa se realizará una entrevista técnica para revisar la solución. Puedes usar documentación e IA, pero deberás explicar lo que entregues. Si no terminas algo, explica cómo lo harías.

## 🏆 Criterios de evaluación

- **Automatización:** despliegue claro, repetible y con versiones identificables.
- **Buenas prácticas:** en contenedores, Kubernetes y pipelines.
- **Diagnóstico:** capacidad para encontrar la causa de un problema y explicarla.
- **Mantenibilidad:** legibilidad, con una estructura de archivos clara y consistente.
- **Documentación:** otra persona puede reproducir tu solución.

## ⭐ Bonus (opcional)

No es obligatorio, pero **se valorará mucho** y puede marcar la diferencia en la selección. Preferimos pocos puntos y bien resueltos.

- ☁️ Publicar en Artifact Registry (preferido) y desplegar en GKE.
- 📊 Métricas, logs o alertas, de preferencia con Datadog; como alternativa, Prometheus y Grafana.
- 🔔 Notificar el resultado del despliegue en Slack.
- 🖥️ Ejecutar el pipeline en un runner self-hosted.
- 🗂️ Guardar los reportes en Cloud Storage.
- 🛡️ Ingress, HPA, NetworkPolicy o PodDisruptionBudget.
- 📝 Agregar en la documentación las decisiones técnicas relevantes.

---

Para cualquier duda o consulta, contacta a talentohumano@kambista.com.

¡Muchos éxitos! 🚀

## Mi solución

### Arquitectura
La solución implementa una API REST (reports-api) desplegada en Kubernetes mediante un flujo automatizado de CI/CD:

Desarrollo local: El desarrollador realiza cambios o fusiones de ramas y ejecuta `git push` hacia GitHub.
CI/CD obligatorio: GitHub Actions ejecuta pruebas y lint, publica la imagen versionada en GitHub Container Registry y usa Skaffold para desplegarla en un clúster `kind` temporal. Los ambientes `qa` y `production` se simulan dentro del workflow y se reflejan mediante `APP_ENV`.
Bonus GCP: De forma separada al pipeline obligatorio, la imagen `v1` se publicó en Artifact Registry y se desplegó manualmente con el overlay `k8s/overlays/gcp` en un clúster GKE Standard zonal (`us-central1-a`).
Runtime en GCP: Dentro del clúster se ejecutaron los pods de reports-api (expuestos mediante un Service tipo LoadBalancer) y MongoDB con almacenamiento persistente (PersistentVolumeClaim / Persistent Disk). Los reportes se almacenaron en un bucket privado de Cloud Storage autenticado mediante Workload Identity.
Diagrama de arquitectura: https://drive.google.com/file/d/1yB8j-ktzZuXeNsj2dPcsYsEGygFJbn7I/view?usp=sharing

### Ejecución local

La API puede ejecutarse localmente con Node.js y una instancia accesible de MongoDB:

```bash
npm ci
cp .dist.env .env
npm start
```

Luego se comprueba con `curl http://localhost:3000/health` y `curl http://localhost:3000/ready`. Las pruebas automatizadas y el lint se ejecutan con `npm test` y `npm run lint`.

### Docker
- Imagen base: node:24-alpine para tener una imagen ligera
- Seguridad y producción: instalación con `npm ci --omit=dev` (solo dependencias de producción), ejecución como usuario no root (`node`) y arranque con `node src/server.js`
- Contexto Limpio: .dockerignore excluye .env .git pruebas y documentación
- Construcción local: Docker build -t reports-api:v1 .

### Kubernetes
- Manifiestos en el directorio k8s/base: Organizados con kustomize para separar la configuración base (local/kind) del entorno GCP
- Recursos para reports-api:
1. Namespace: `kambista`
2. ConfigMap
3. Deployment
4. Service
- Recursos para MongoDB:
1. Deployment
2. Service
3. PersistentVolumeClaim
- Resiliencia: Probes de liveness(Health) y readiness(Ready)
- Automatización: Se utiliza skaffold.yaml para la orquestación de construcción, renderizado, despliegue y verificación dentro del clúster

### Troubleshooting
Los manifiestos de la carpeta broken-deployment/ fueron aplicados en el namespace devops-test. Los problemas fueron diagnosticados y corregidos progresivamente hasta conseguir que todos los pods quedaran listos y que los endpoints /health, /ready y /reports respondieran correctamente a través del Service.

Error 1: pods de la API no están listos
Síntoma
El Deployment de la API reports-api crea dos pods, pero ninguno está listo para recibir tráfico.

Comandos utilizados
kubectl get all -n devops-test
kubectl get pods -n devops-test
Evidencia
Al listar los recursos principales de carga de trabajo y red, se observa que ambos pods están en READY 0/1 con estado ImagePullBackOff. No pudieron descargar la imagen.

Causa
La imagen configurada en el Deployment de la API es reports-api:v0. La imagen creada y que se debe utilizar es reports-api:v1.

Corrección
Se actualizó el Deployment de la api con la imagen correcta.

Error 2: variable de entorno de la dirección de MongoDB
Síntoma
Después de cambiar a la imagen correcta, se despliegan los cambios, pero los pods quedan en estado CrashLoopBackOff. Se descarga la imagen, pero por alguna razón no logran permanecer en estado Running.

Comandos utilizados
kubectl logs reports-api-647857d75d-mtpkf -n devops-test --previous

Evidencia
Los logs de la ejecución anterior al reinicio muestran:
throw new Error('Falta la variable de entorno MONGODB_URI');

Causa
En configmap.yaml, la variable declarada es MONGO_URL, cuando debe ser MONGODB_URI.

Error 3: manifiesto incorrecto en readinessProbe
Síntoma
Los pods están en estado Running, pero con READY 0/1. Cuando se invoca el método /ready, el resultado devuelve ready.

Comandos utilizados
kubectl get pods -n devops-test
kubectl describe pod reports-api-647857d75d-2plhs -n devops-test
Invoke-RestMethod http://localhost:3000/ready

Evidencia
Events:
  Type     Reason     Age                  From               Message
  ----     ------     ----                 ----               -------
  Normal   Scheduled  41m                  default-scheduler  Successfully assigned devops-test/reports-api-647857d75d-2plhs to kambista-dev-control-plane
  Normal   Pulled     41m                  kubelet            spec.containers{reports-api}: Container image "reports-api:v1" already present on machine and can be accessed by the pod
  Normal   Created    41m                  kubelet            spec.containers{reports-api}: Container created
  Normal   Started    41m                  kubelet            spec.containers{reports-api}: Container started
  Warning  Unhealthy  82s (x261 over 41m)  kubelet            spec.containers{reports-api}: Readiness probe failed: HTTP probe failed with statuscode: 404

Causa
En deployment.yaml, el readinessProbe está declarado en /readiness, mientras que el endpoint correcto de la aplicación es /ready.

Error 4: puertos incoherentes
Síntoma
No se establece correctamente el port-forward, se inicia pero las msolicitudes fallan por que el service reenvía el tráfico al puerto 8080, donde la app no está esuchando

Comandos utilizados
kubectl port-forward service/reports-api 3000:80 -n devops-test

Evidencia
Resultado del comando:
Forwarding from 127.0.0.1:3000 -> 8080
Forwarding from [::1]:3000 -> 8080
Handling connection for 3000
E1228 10:24:49.556212 12180 portforward.go:522] "Unhandled Error" err="an error occurred forwarding 3000 -> 8080: error forwarding port 8080 to pod 945417605bf2cffa8551faf6ac49a86ba9ada191de83a281502f756684523b60, uid : failed to execute portforward in network namespace \"/var/run/netns/cni-3fde2fd6-d238-0302-a9ba-5326c994d5b8\": failed to connect to localhost:8080 inside namespace \"945417605bf2cffa8551faf6ac49a86ba9ada191de83a281502f756684523b60\", IPv4: dial tcp4 127.0.0.1:8080: connect: connection refused IPv6 dial tcp6 [::1]:8080: connect: connection refused"

Causa
En service.yaml, el targetPort está configurado con el puerto 8080, pero la API escucha en el puerto 3000.

Corrección
En service.yaml, se corrigió el targetPort de 8080 a 3000.

Error 5: MongoDB no tiene almacenamiento persistente
Síntoma
El almacenamiento es efímero y no conserva los reportes cuando se eliminan los pods.

Comandos utilizados
kubectl get pvc -n devops-test
Evidencia
Al observar mongodb.yaml, se identifican dos recursos: un Service y un Deployment. Falta un recurso PersistentVolumeClaim. El comando para listar los PVC confirma que no existe ninguno en el namespace.

Causa
En mongodb.yaml no está configurado el almacenamiento persistente.

Corrección
Se agregó un recurso de tipo PersistentVolumeClaim en mongodb.yaml.

Verificación final

- Todos los pods están en estado `Running` y `Ready`.
- Los deployments tienen todas sus réplicas disponibles.
- El PVC de MongoDB está en estado `Bound`.
- `GET /health` responde `200` a través del Service.
- `GET /ready` responde `200` a través del Service.
- Un reporte permanece almacenado después de recrear el pod de MongoDB.

### CI/CD

La automatización se implementó con GitHub Actions mediante cuatro workflows:

- quality.yml: ejecuta npm ci, pruebas, lint y construcción de la imagen Docker en pushes a main, "feature/**`", "fix/**" y pull requests.
- deploy-reusable.yml: workflow reutilizable que recibe service_name y environment, valida que el ambiente sea qa o production, publica una imagen versionada, crea un clúster kind temporal, renderiza y valida los manifiestos con Skaffold, despliega y ejecuta pruebas de humo.
- deploy-qa.yml: llama al workflow reutilizable en pushes a "feature/**" y "fix/**", además de admitir ejecución manual.
- deploy-production.yml: llama al workflow reutilizable en pushes a main, además de admitir ejecución manual.

Las imágenes se publican en GitHub Container Registry con una etiqueta inmutable por ambiente, ejecución e intento (`qa-v6-1`, `production-v1-1`, etc.). Esto evita colisiones entre los workflows de QA y producción y también entre reintentos. El pipeline no utiliza `latest`. Cada clúster `kind` de QA o producción es temporal y existe únicamente durante la ejecución del runner.

Evidencias:

- [Quality exitoso en `main`](https://github.com/EliasCarmin/challenge-devOps/actions/runs/53071472378).
- [Despliegue de QA exitoso](https://github.com/EliasCarmin/challenge-devOps/actions/runs/53067249758).
- [Despliegue de producción exitoso en `main`](https://github.com/EliasCarmin/challenge-devOps/actions/runs/53086172005).
- [Rollback manual exitoso a `production-v2-1`](https://github.com/EliasCarmin/challenge-devOps/actions/runs/53086518256).
- Imagen de QA publicada en GitHub Container Registry; las nuevas ejecuciones usan etiquetas como `qa-v<run>-<attempt>` y `production-v<run>-<attempt>`.

La ejecución manual con workflow_dispatch estará disponible desde la rama predeterminada cuando los workflows sean integrados en main. El workflow reutilizable no aparece como opción independiente porque se invoca mediante workflow_call.

### Rollback

Se contemplan dos mecanismos:

1. **Rollback rápido de Kubernetes:** consultar el historial y regresar a la revisión anterior.

   ```bash
   kubectl rollout history deployment/reports-api -n kambista
   kubectl rollout undo deployment/reports-api -n kambista
   kubectl rollout status deployment/reports-api -n kambista
   bash scripts/verify-deployment.sh kambista reports-api reports-api 3000 3000
   ```

2. **Rollback automatizado de producción:** ejecutar manualmente `Deploy production` e indicar en `image_tag` una etiqueta anterior, por ejemplo `production-v1-1`. El workflow descarga esa imagen inmutable, la despliega en un clúster `kind` temporal y verifica el rollout, `/health` y `/ready` sin reconstruirla.

El rollback local fue probado cambiando de reports-api:v1 a reports-api:v2 y ejecutando posteriormente kubectl rollout undo. El Deployment regresó a reports-api:v1; "/health" y "/ready" respondieron correctamente después de la recuperación.

### Observabilidad

Para el diagnóstico cotidiano, los recursos pueden inspeccionarse sin depender de nombres de pods históricos:

```bash
kubectl get deployments,pods,services,pvc -n kambista
kubectl rollout status deployment/reports-api -n kambista
kubectl logs deployment/reports-api -n kambista --all-pods=true
kubectl logs deployment/reports-api -n kambista --all-pods=true --previous
kubectl describe deployment/reports-api -n kambista
kubectl get events -n kambista --sort-by=.metadata.creationTimestamp
```

La observabilidad del clúster GKE se implementó con el chart oficial de Datadog desplegado mediante Helm. La configuración versionada se encuentra en `k8s/datadog-values.yaml`; la API key no se almacena en Git, sino en el Secret de Kubernetes `datadog-secret` dentro del namespace `datadog`.

El Agent recopila métricas de Kubernetes y logs de los contenedores del namespace `kambista`. En GKE con Container-Optimized OS se deshabilitaron `systemProbe` y `discovery`, ya que esas funciones intentaban escribir cabeceras eBPF en `/usr/src`, una ruta de solo lectura en los nodos utilizados.

La instalación es reproducible sin incluir la API key en los valores de Helm:

```bash
kubectl create namespace datadog
kubectl create secret generic datadog-secret \
  --namespace datadog \
  --from-literal=api-key="${DD_API_KEY}"

helm repo add datadog https://helm.datadoghq.com
helm repo update
helm upgrade --install datadog datadog/datadog \
  --namespace datadog \
  --values k8s/datadog-values.yaml
```

Se creó el monitor `[GKE] reports-api con menos de 2 réplicas disponibles` con la consulta:

```text
avg(last_5m):avg:kubernetes_state.deployment.replicas_available{kube_namespace:kambista,kube_deployment:reports-api} < 2
```

El monitor notifica al canal de Slack `#kambista-devops-alerts` cuando el Deployment tiene menos de dos réplicas disponibles y cuando se recupera. La prueba controlada consistió en reducir `reports-api` a una réplica durante siete minutos y restaurarlo posteriormente:

```powershell
kubectl scale deployment/reports-api --namespace=kambista --replicas=1
kubectl get deployment reports-api --namespace=kambista

kubectl scale deployment/reports-api --namespace=kambista --replicas=2
kubectl rollout status deployment/reports-api --namespace=kambista --timeout=5m
```

Datadog cambió a `Alert` mientras Kubernetes permaneció en `1/1` y Slack recibió la notificación de degradación. Después de restaurar el Deployment a `2/2` y completarse la ventana de evaluación de cinco minutos, el monitor regresó a `OK` y Slack recibió la recuperación.

![Monitor de Datadog recuperado](docs/images/datadog-monitor-recovery.png)

![Alerta y recuperación de Datadog en Slack](docs/images/slack-datadog-alert-recovery.png)

### Despliegue en GCP

La solución se desplegó en un clúster GKE Standard zonal con los siguientes recursos:

- Proyecto: `kambista challenge devops` (`kambista-challenge-devops`).
- Región y zona: `us-central1` / `us-central1-a`.
- Clúster: `kambista-devops`.
- Artifact Registry: `kambista-devops-callenge`.
- Bucket: `kambista-devops-challenge-storage`.
- Google Service Account: `reports-api-gsa`.

Las APIs necesarias se habilitaron mediante la CLI de Google Cloud:

```powershell
gcloud services enable `
  container.googleapis.com `
  artifactregistry.googleapis.com `
  storage.googleapis.com `
  cloudresourcemanager.googleapis.com `
  iam.googleapis.com `
  iamcredentials.googleapis.com `
  sts.googleapis.com `
  serviceusage.googleapis.com `
  --project=$env:PROJECT_ID
```

El clúster reproducible utilizado para la prueba fue GKE Standard zonal, con un solo nodo y Workload Identity habilitado:

```bash
gcloud container clusters create "kambista-devops" \
  --project="kambista-challenge-devops" \
  --zone="us-central1-a" \
  --machine-type="e2-standard-2" \
  --num-nodes=1 \
  --disk-type="pd-standard" \
  --disk-size="30" \
  --workload-pool="kambista-challenge-devops.svc.id.goog" \
  --release-channel=regular \
  --enable-ip-alias \
  --enable-shielded-nodes
```

Después de crear el clúster se autorizó a la Kubernetes Service Account para utilizar la Google Service Account:

```bash
gcloud iam service-accounts add-iam-policy-binding \
  "reports-api-gsa@kambista-challenge-devops.iam.gserviceaccount.com" \
  --project="kambista-challenge-devops" \
  --role="roles/iam.workloadIdentityUser" \
  --member="serviceAccount:kambista-challenge-devops.svc.id.goog[kambista/reports-api]"
```

El overlay `k8s/overlays/gcp` configura dos réplicas de la API, un Service `LoadBalancer`, un PVC de `10Gi` para MongoDB y un Kubernetes Service Account vinculado con la GSA mediante Workload Identity. La aplicación accede al bucket sin archivos de claves JSON estáticas.

Los recursos persistentes y de bajo costo son Artifact Registry, las imágenes versionadas, el bucket, la GSA, las políticas IAM y el presupuesto. GKE, el nodo, el LoadBalancer y los discos son recursos temporales que deben eliminarse al finalizar las pruebas para evitar costos innecesarios.

#### Verificación funcional en GKE

Se obtuvo la dirección temporal del LoadBalancer y se comprobaron los endpoints de salud:

```powershell
$API_IP = kubectl get service reports-api `
  --namespace=kambista `
  --output=jsonpath='{.status.loadBalancer.ingress[0].ip}'

Invoke-RestMethod -Uri "http://$($API_IP):3000/health"
Invoke-RestMethod -Uri "http://$($API_IP):3000/ready"
```

Resultado de la prueba realizada el 31 de diciembre de 2026:

```text
/health -> {"status":"ok"}
/ready  -> {"status":"ready"}
```

Se creó un reporte mediante el endpoint público:

```powershell
$report = Invoke-RestMethod `
  -Uri "http://$($API_IP):3000/reports" `
  -Method Post `
  -ContentType "application/json" `
  -Body (@{
    title = "Prueba GKE"
    description = "Reporte creado desde GKE usando Workload Identity"
  } | ConvertTo-Json)
```

La API respondió desde el ambiente de producción y devolvió una ubicación en Cloud Storage:

```text
id          : aa5d1e8d-5da6-46a1-92e8-69ab46a39997
environment : production
location    : gs://kambista-devops-challenge-storage/aa5d1e8d-5da6-46a1-92e8-69ab46a39997.json
```

Se verificaron la existencia y el contenido del objeto:

```powershell
gcloud storage ls $report.location
gcloud storage cat $report.location
```

También se consultó el documento asociado en MongoDB:

```powershell
kubectl exec `
  --namespace=kambista `
  deployment/mongodb `
  -- mongosh reports `
  --quiet `
  --eval "db.reports.findOne({id: '$($report.id)'})"
```

Cloud Storage y MongoDB contenían el mismo identificador. Esta prueba validó de extremo a extremo el LoadBalancer, las probes, la API, MongoDB con almacenamiento persistente, Cloud Storage y Workload Identity.

Durante el primer despliegue, la API intentó conectarse antes de que MongoDB aceptara conexiones. La readiness probe respondió `503` y evitó enviar tráfico a los pods no preparados. Se agregó el init container `wait-for-mongodb` para que el contenedor principal arranque únicamente cuando el puerto de MongoDB esté disponible.

#### Evidencia visual

Los recursos desplegados y la persistencia del reporte se documentan con capturas que no contienen claves, tokens ni secretos.

![Workloads desplegados en GKE](docs/images/gke-workloads.png)

![Imagen versionada en Artifact Registry](docs/images/artifact-registry.png)

![Reporte almacenado en Cloud Storage](docs/images/cloud-storage-report.png)

### Costos estimados
Los costos presentados corresponden a una estimación referencial elaborada en la calculadora oficial de GCP (con un techo estimado de $92.23 USD según la configuración cotizada). El gasto real dependerá de las horas que permanezcan activos el clúster y el Load Balancer.

Supuestos principales:

Región / Zona: us-central1

GKE Standard zonal: 1 clúster + 1 nodo

Almacenamiento y red: Discos persistentes estándar (boot disk + PVC de MongoDB), 1 Load Balancer externo, Artifact Registry, Cloud Storage regional y Cloud Logging con volumen bajo.

Estimación en GCP Pricing Calculator: https://cloud.google.com/products/calculator?dl=CjhDaVF4Wm1ZNE1ESmlNeTB5TXpRMExUUXhNMkl0T1dJeVlTMDBZelJtTkdZMU1UVm1ZVEVRQVE9PRAPGiRGMzBFRkRDNy03NDA4LTQzMUYtQUVFNy0wQjJDM0U0MzU1MzA

#### Eliminación de recursos temporales

Para detener los costos de GKE después de las pruebas se incluye `scripts/destroy-gke.sh`. El script elimina primero los namespaces `kambista` y `datadog`, permitiendo que Kubernetes libere el LoadBalancer y el PersistentVolume de MongoDB, y después elimina el clúster zonal:

```bash
PROJECT_ID=kambista-challenge-devops \
CLUSTER_NAME=kambista-devops \
CLUSTER_ZONE=us-central1-a \
bash scripts/destroy-gke.sh
```

Al finalizar, el script lista reglas de forwarding, discos y direcciones para detectar recursos huérfanos. Se conservan intencionalmente Artifact Registry, las imágenes versionadas, Cloud Storage, la GSA y sus políticas IAM porque son recursos de bajo costo y sirven como evidencia de la solución.

El 31 de diciembre de 2026 se ejecutó este procedimiento y se comprobó que no quedaron clústeres, instancias, reglas de forwarding, direcciones IP reservadas ni discos persistentes en el proyecto.

### Decisiones técnicas

- Se utilizó Kustomize para mantener una base reutilizable y aplicar únicamente los cambios específicos de GCP mediante un overlay.
- La disponibilidad se valida con probes de Kubernetes y un `initContainer` evita que la API arranque antes de que MongoDB acepte conexiones.
- Workload Identity reemplaza las claves JSON estáticas para el acceso a Cloud Storage.
- Las imágenes usan etiquetas versionadas; no se publica ni despliega `latest`.
- Los recursos GKE son temporales y cuentan con un procedimiento de eliminación verificable; Artifact Registry y Cloud Storage se conservan como evidencia de bajo costo.
- Datadog se configuró sin secretos versionados y con ajustes compatibles con Container-Optimized OS.
