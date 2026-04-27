class EnrollmentModel {
  int?   id;
  int    studentId;
  int    courseId;
  String? studentName;
  String? courseName;

  EnrollmentModel({
    this.id,
    required this.studentId,
    required this.courseId,
    this.studentName,
    this.courseName,
  });

  factory EnrollmentModel.fromMap(Map<String, dynamic> m) =>
      EnrollmentModel(
        id:          m['id'],
        studentId:   m['studentId'],
        courseId:    m['courseId'],
        studentName: m['studentName'],
        courseName:  m['courseName'],
      );

  Map<String, dynamic> toMap() =>
      {'id': id, 'studentId': studentId, 'courseId': courseId};
}