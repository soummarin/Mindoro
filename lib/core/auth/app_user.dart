class AppUser {
  const AppUser({
    required this.id,
    this.email,
    this.isDemo = false,
  });

  final String id;
  final String? email;
  final bool isDemo;
}
