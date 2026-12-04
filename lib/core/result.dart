/// Resultado tipado para operações assíncronas nos ViewModels (padrão Result).
/// Evita `try/catch` repetitivo nas Views e garante exaustividade via `switch`.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message);

  final String message;
}
