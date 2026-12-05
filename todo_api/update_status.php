<?php
require "db.php";

$id = (int) ($_POST["id"] ?? 0);
$status = $_POST["status"] ?? "";
if ($id <= 0 || ($status !== "0" && $status !== "1")) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "A task ID and valid status are required"]);
    exit;
}

$stmt = mysqli_prepare($conn, "UPDATE tasks SET status = ? WHERE id = ?");
if (!$stmt || !mysqli_stmt_bind_param($stmt, "ii", $status, $id) || !mysqli_stmt_execute($stmt)) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not change the task status"]);
    exit;
}

echo json_encode(["success" => true]);
mysqli_stmt_close($stmt);
mysqli_close($conn);
