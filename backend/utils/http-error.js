/** Lỗi có mã HTTP và câu tiếng Việt để trả thẳng cho app. */
class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

module.exports = { HttpError };
