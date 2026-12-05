<?php
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");

mysqli_report(MYSQLI_REPORT_OFF);
$host = getenv("TODO_DB_HOST") ?: "127.0.0.1";
$user = getenv("TODO_DB_USER") ?: "root";
$password = getenv("TODO_DB_PASSWORD");
$port = (int) (getenv("TODO_DB_PORT") ?: 3306);
$conn = mysqli_connect($host, $user, $password === false ? "" : $password, "todo_db", $port);

if (!$conn || !mysqli_set_charset($conn, "utf8mb4")) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not connect to MySQL"]);
    exit;
}
