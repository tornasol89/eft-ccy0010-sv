#!/bin/bash
# User data de la plantilla LT-Web-SV (Amazon Linux 2023)
# Reemplazar __DBHOST__, __DBPASS__ y __BUCKET__ antes de usar (la contrasena real NO se sube al repositorio)
dnf install -y httpd php php-mysqlnd
cat > /var/www/html/index.php <<'PHP'
<?php
$t = file_get_contents('http://169.254.169.254/latest/api/token', false, stream_context_create(['http'=>['method'=>'PUT','header'=>"X-aws-ec2-metadata-token-ttl-seconds: 60\r\n"]]));
$ctx = stream_context_create(['http'=>['header'=>"X-aws-ec2-metadata-token: $t\r\n"]]);
$id = file_get_contents('http://169.254.169.254/latest/meta-data/instance-id', false, $ctx);
$az = file_get_contents('http://169.254.169.254/latest/meta-data/placement/availability-zone', false, $ctx);
$bucket = '__BUCKET__';
mysqli_report(MYSQLI_REPORT_OFF);
$db = @new mysqli('__DBHOST__', 'admin', '__DBPASS__', 'appdb');
$estado = 'sin conexion'; $visitas = '-';
if (!$db->connect_errno) {
  $db->query('CREATE TABLE IF NOT EXISTS visitas (id INT AUTO_INCREMENT PRIMARY KEY, instancia VARCHAR(40), az VARCHAR(20), fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP)');
  $db->query("INSERT INTO visitas (instancia, az) VALUES ('$id','$az')");
  $visitas = $db->query('SELECT COUNT(*) c FROM visitas')->fetch_assoc()['c'];
  $estado = 'conectada';
}
?>
<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Sitio SV</title>
<link rel="stylesheet" href="https://<?= $bucket ?>.s3.amazonaws.com/assets/style.css"></head>
<body><img src="https://<?= $bucket ?>.s3.amazonaws.com/assets/logo.svg" height="60">
<h1>Sitio de tres capas SV</h1>
<p>Instancia: <?= $id ?> | Zona: <?= $az ?></p>
<p>Base de datos: <?= $estado ?> | Visitas registradas: <?= $visitas ?></p></body></html>
PHP
echo ok > /var/www/html/health.html
systemctl enable --now httpd
