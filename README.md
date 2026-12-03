# EFT CCY0010 Soluciones Cloud: sitio web de tres capas en AWS

Autora: Solange Valdebenito Rojas (SV)

Sitio web de tres capas en AWS Academy Learner Lab (us-east-1):

- VPC SV-vpc (10.0.0.0/16) con 2 subredes publicas y 2 privadas en 2 zonas de disponibilidad
- ALB-SV + Auto Scaling Group ASG-SV (min 2, max 4) con instancias EC2-Web-SV
- RDS MySQL Multi-AZ (rds-sv) en subredes privadas
- Bucket S3 para recursos estaticos (assets/)
- Grupos de seguridad encadenados con minimo privilegio

## Contenido
- `user-data.sh`: script de inicio de la plantilla LT-Web-SV (instala Apache y PHP, publica la app y `health.html`).
- `assets/style.css`, `assets/logo.svg`: recursos estaticos que se suben al bucket.

## Despliegue resumido
1. Crear VPC, subredes, IGW y tablas de ruteo.
2. Crear los grupos de seguridad (ALB 80 desde Internet, Web 80 desde ALB, RDS 3306 desde Web).
3. Crear RDS Multi-AZ en las subredes privadas.
4. Subir `assets/` al bucket S3.
5. Crear la plantilla de lanzamiento con `user-data.sh` (reemplazando los marcadores `__DBHOST__`, `__DBPASS__`, `__BUCKET__`).
6. Crear el ALB con verificacion de estado `/health.html` y el ASG asociado.

La contrasena de la base de datos no se incluye en este repositorio.
