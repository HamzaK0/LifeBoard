class BoardTask {
  final int id;
  final String title;
  final bool completed;

  const BoardTask({
    required this.id,
    required this.title,
    required this.completed,
  });

  factory BoardTask.fromApi(Map<String, dynamic> item) {
    return BoardTask(
      id: int.parse(item['id'].toString()),
      title: item['title'] as String,
      completed: item['status'].toString() == '1',
    );
  }
}
