<?php
require "db.php";

$id = (int) ($_POST["id"] ?? 0);
$title = trim($_POST["title"] ?? "");
if ($id <= 0 || $title === "") {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "A task ID and title are required"]);
    exit;
}

$stmt = mysqli_prepare($conn, "UPDATE tasks SET title = ? WHERE id = ?");
if (!$stmt || !mysqli_stmt_bind_param($stmt, "si", $title, $id) || !mysqli_stmt_execute($stmt)) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not edit the task"]);
    exit;
}

echo json_encode(["success" => true]);
mysqli_stmt_close($stmt);
mysqli_close($conn);
