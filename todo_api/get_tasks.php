<?php
require "db.php";

$result = mysqli_query($conn, "SELECT id, title, status FROM tasks ORDER BY id DESC");
if (!$result) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Could not read tasks"]);
    exit;
}

$tasks = [];
while ($row = mysqli_fetch_assoc($result)) {
    $tasks[] = [
        "id" => (int) $row["id"],
        "title" => $row["title"],
        "status" => (int) $row["status"]
    ];
}

echo json_encode(["success" => true, "tasks" => $tasks]);
mysqli_close($conn);
