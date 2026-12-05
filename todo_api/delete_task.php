<?php
require "db.php";

$id = (int) ($_POST["id"] ?? 0);
if ($id <= 0) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "A task ID is required"]);
    exit;
}

$stmt = mysqli_prepare($conn, "DELETE FROM tasks WHERE id = ?");
if (!$stmt || !mysqli_stmt_bind_param($stmt, "i", $id) || !mysqli_stmt_execute($stmt)) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not delete the task"]);
    exit;
}

echo json_encode(["success" => true]);
mysqli_stmt_close($stmt);
mysqli_close($conn);
