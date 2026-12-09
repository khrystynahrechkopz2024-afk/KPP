/// Роль користувача визначає, яка версія інтерфейсу відображається.
enum UserRole {
  seeker('Шукаю роботу'),
  employer('Роботодавець');

  const UserRole(this.label);

  final String label;

  static UserRole fromName(String? name) =>
      UserRole.values.firstWhere((r) => r.name == name,
          orElse: () => UserRole.seeker);
}
