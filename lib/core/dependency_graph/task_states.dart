/// State of a checklist task within the dependency graph.
enum TaskState {
  /// At least one prerequisite is not done yet.
  locked,

  /// All prerequisites are done; the task can be started.
  available,

  /// Completed by the user.
  done,
}
