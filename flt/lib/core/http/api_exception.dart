/// 接口异常：业务错误、网络错误、未登录
class ApiException implements Exception {
  ApiException(this.message, {this.code = -1});

  final String message;
  final int code;

  @override
  String toString() => message;
}

/// 登录态失效，需要跳登录
class UnauthorizedException extends ApiException {
  UnauthorizedException([super.message = '登录已过期，请重新登录']) : super(code: 401);
}
