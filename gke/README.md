# Prueba opcional en GKE Autopilot

Este laboratorio usa un proyecto de prueba dedicado con facturación habilitada. El operador ejecuta los comandos desde la raíz del clon con Bash, Google Cloud CLI autenticada, gke-gcloud-auth-plugin, Docker, kubectl, jq y curl. La ruta de GitHub Actions en kind sigue siendo independiente. Crear recursos consume créditos o genera cargos. Retira el clúster al terminar.

## Preparar un proyecto vacío

Define PROJECT_ID con el identificador de tu proyecto dedicado. Usa una terminal exclusiva para la prueba. Al terminar ciérrala para volver a usar tu proyecto y kubeconfig habituales desde la terminal anterior. El kubeconfig temporal separa GKE de los contextos locales.

```bash
P=${PROJECT_ID:?Define PROJECT_ID}
R=us-central1
B=$P-objects
N=lab-nodes@$P.iam.gserviceaccount.com
I=$R-docker.pkg.dev/$P/reports/reports-api
export CLOUDSDK_CORE_PROJECT="$P"
export KUBECONFIG="$(mktemp -d)/config"
gcloud services enable container.googleapis.com artifactregistry.googleapis.com storage.googleapis.com compute.googleapis.com iam.googleapis.com
gcloud iam service-accounts create lab-nodes
gcloud projects add-iam-policy-binding "$P" --member="serviceAccount:$N" --role=roles/container.defaultNodeServiceAccount
gcloud artifacts repositories create reports --repository-format=docker --location="$R" --immutable-tags
gcloud artifacts repositories add-iam-policy-binding reports --location="$R" --member="serviceAccount:$N" --role=roles/artifactregistry.reader
gcloud storage buckets create "gs://$B" --location="$R" --uniform-bucket-level-access --public-access-prevention --soft-delete-duration=0s
```

Espera a que cada operación concluya antes de avanzar. En un proyecto nuevo la propagación de IAM puede tardar. Si un servicio recién habilitado rechaza una operación, comprueba primero las APIs y vuelve a probar ese paso. El bucket está pensado para datos sintéticos y los borrados son definitivos.

## Publicar y desplegar

```bash
gcloud auth configure-docker "$R-docker.pkg.dev"
docker build --platform linux/amd64 --label org.opencontainers.image.revision="$(git rev-parse HEAD)" -t "$I:v1" .
docker push "$I:v1"
gcloud container clusters create-auto reports --region="$R" --service-account="$N" --release-channel=regular
gcloud container clusters get-credentials reports --region="$R"
num=$(gcloud projects describe "$P" --format='value(projectNumber)')
principal="principal://iam.googleapis.com/projects/$num/locations/global/workloadIdentityPools/$P.svc.id.goog/subject/ns/reports-gke/sa/reports-writer"
gcloud storage buckets add-iam-policy-binding "gs://$B" --role=roles/storage.objectCreator --member="$principal"
scripts/deploy-gke.sh "$P" "$R" "$B" v1
scripts/verify-gke.sh "$P" "$R" "$B"
```

Si solo cambias el bucket, actualiza los permisos de la identidad en el nuevo destino. Después de aplicar el ConfigMap con `deploy-gke.sh`, ejecuta `kubectl -n reports-gke rollout restart deployment/reports-api` y espera con `kubectl -n reports-gke rollout status deployment/reports-api --timeout=600s` antes de verificar. Con el mismo digest, un cambio de ConfigMap por sí solo no actualiza la variable de entorno de los pods en ejecución.

Las versiones del repositorio privado son independientes de GHCR. Usa una etiqueta nueva al cambiar la imagen. El script resuelve su digest y Kustomize lo fija tanto en la API como en su initContainer. Los manifiestos temporales quedan en .artifacts/. Se reutilizan los recursos locales con dos réplicas fijas, PDB, NetworkPolicy y PVC. Se omiten el Ingress y las pruebas de carga para mantener la API interna.

El nodo puede descargar la imagen. La identidad de Kubernetes reports-writer obtiene permisos de creación en un solo bucket mediante Workload Identity Federation, sin claves JSON. El operador verifica la lectura con su propia sesión. La API guarda el objeto y luego el documento. Una caída entre ambas escrituras podría dejar un objeto huérfano. El laboratorio usa MongoDB de una réplica sin autenticación y solo datos de prueba.

## Diagnóstico y retiro

Al arrancar desde cero, Autopilot puede tardar en asignar nodos. Revisa los eventos del pod y del volumen antes de cambiar los recursos solicitados.

```bash
kubectl -n reports-gke get pods,pvc,events
kubectl -n reports-gke logs deployment/reports-api -c wait-for-mongo
kubectl -n reports-gke logs deployment/reports-api -c reports-api
```

El siguiente retiro destruye los datos de MongoDB del laboratorio. Úsalo solo en el proyecto dedicado después de verificar el reporte y guardar las evidencias. Elimina el namespace antes que el clúster para que el controlador de almacenamiento pueda liberar el disco. Confirma que el volumen ya desapareció antes de eliminar el clúster.

```bash
ctx="gke_${P}_${R}_reports"
kubectl --context "$ctx" delete namespace reports-gke --wait=true
kubectl --context "$ctx" get pv
gcloud compute disks list --project="$P"
gcloud storage buckets remove-iam-policy-binding "gs://$B" --role=roles/storage.objectCreator --member="$principal"
gcloud container clusters delete reports --region="$R" --project="$P"
gcloud container clusters list --project="$P"
gcloud compute disks list --project="$P"
```

El repositorio y el bucket son independientes del clúster. Si los conservas como evidencia, revisa el consumo de almacenamiento y retíralos cuando termine la evaluación.
