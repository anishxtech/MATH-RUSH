class Question {
  const Question({
    required this.left,
    required this.right,
    required this.operator,
    required this.answer,
    required this.options,
  });

  final int left;
  final int right;
  final String operator;
  final int answer;
  final List<int> options;

  String get text => '$left $operator $right';

  int get correctIndex => options.indexOf(answer);
}
