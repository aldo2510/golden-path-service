# golden-path-service
Public template repository for bootstrapping services with a documented structure, CI pipeline, ownership, dependency updates, and contribution templates.

## Servicio Node.js

Requiere Node.js 22 o superior. `npm start` escucha en `0.0.0.0:3000`;
`PORT` permite cambiar el puerto. `GET /health/live` y `GET /health/ready`
son los endpoints de las probes. Ejecute `npm test` para las pruebas.

```sh
docker build -t golden-path-service:local .
docker run --rm -p 3000:3000 golden-path-service:local
```

La imagen multi-stage ejecuta el servicio como el usuario no privilegiado `node`.

## Helm

```sh
helm lint deploy/helm/golden-path-service
helm install golden-path-service deploy/helm/golden-path-service \
  --set image.repository=example/golden-path-service \
  --set image.tag=1.0.0
```

Configure imagen, réplicas, puerto, probes y recursos en
`deploy/helm/golden-path-service/values.yaml`. El puerto del contenedor
también se comunica al proceso mediante `PORT`. El chart no incluye ingress ni
secretos de aplicación.

## Base de datos

`terraform/modules/database` crea una instancia AWS RDS PostgreSQL privada con
almacenamiento cifrado, backups, protección contra borrado y contraseña
administrada por AWS Secrets Manager. Requiere una DB subnet group y security
groups existentes. El proveedor AWS y la región se configuran en el módulo
consumidor.

```hcl
module "database" {
  source = "./terraform/modules/database"

  identifier             = "example-service"
  db_subnet_group_name   = "private-database-subnets"
  vpc_security_group_ids = ["sg-0123456789abcdef0"]
  master_username        = "serviceadmin"
  tags = {
    Name        = "example-service"
    Environment = "production"
    Owner       = "platform"
  }
}
```

Los tags `Name`, `Environment` y `Owner` son obligatorios y no pueden estar
vacíos. El output `master_user_secret_arn` identifica el secreto; las
aplicaciones necesitan permisos IAM para leerlo y conectividad de red a RDS.
No se expone la contraseña en outputs. La eliminación requiere desactivar
explícitamente `deletion_protection` y crea el snapshot final
`<identifier>-final`; elimine o renombre un snapshot anterior con ese nombre
antes de destruir la instancia.
