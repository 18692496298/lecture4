/// Book 类 —— 图书数据模型（步骤二：完整字段模型化 + toJson 反向验证）
///
/// 对应自主实践第 3 项：JSON 解析失败处理 —— 所有字段模型化，
/// fromJson 对"字段缺失/类型错误"抛出可读的 FormatException，
/// toJson 支持与 fromJson 做 roundtrip 一致性验证。
///
/// 标注：本文件由 TraeCode（AI）辅助生成，本人已通过 dart run、
/// dart test（含 roundtrip 与异常用例）验证，并逐行核对逻辑。
class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final int borrowCount;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.borrowCount,
  });

  /* ---- 可读异常的取值工具：字段缺失/类型错误都给出中文提示 ---- */

  static String reqStr(Map<String, Object?> json, String key) {
    final v = json[key];
    if (v == null) {
      throw FormatException('字段缺失: "$key"（id=${json['id'] ?? '未知'} 的数据不完整）');
    }
    if (v is! String) {
      throw FormatException('字段类型错误: "$key" 应为 String，实际为 ${v.runtimeType}（值: $v）');
    }
    return v;
  }

  static int reqInt(Map<String, Object?> json, String key) {
    final v = json[key];
    if (v == null) {
      throw FormatException('字段缺失: "$key"（id=${json['id'] ?? '未知'} 的数据不完整）');
    }
    if (v is! int) {
      throw FormatException('字段类型错误: "$key" 应为 int，实际为 ${v.runtimeType}（值: $v）');
    }
    return v;
  }

  factory Book.fromJson(Map<String, Object?> json) => Book(
        id: reqStr(json, 'id'),
        title: reqStr(json, 'title'),
        author: reqStr(json, 'author'),
        category: reqStr(json, 'category'),
        borrowCount: reqInt(json, 'borrowCount'),
      );

  /// 反向序列化：供 roundtrip 一致性验证
  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'category': category,
        'borrowCount': borrowCount,
      };

  @override
  bool operator ==(Object other) =>
      other is Book &&
      other.id == id &&
      other.title == title &&
      other.author == author &&
      other.category == category &&
      other.borrowCount == borrowCount;

  @override
  int get hashCode => Object.hash(id, title, author, category, borrowCount);

  @override
  String toString() => 'Book($id, $title, $category, 借阅$borrowCount)';
}
