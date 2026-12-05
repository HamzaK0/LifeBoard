<?php
require "db.php";

$title = trim($_POST["title"] ?? "");
if ($title === "") {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Enter a task title"]);
    exit;
}

$stmt = mysqli_prepare($conn, "INSERT INTO tasks (title) VALUES (?)");
if (!$stmt || !mysqli_stmt_bind_param($stmt, "s", $title) || !mysqli_stmt_execute($stmt)) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not add the task"]);
    exit;
}

echo json_encode(["success" => true]);
mysqli_stmt_close($stmt);
mysqli_close($conn);
