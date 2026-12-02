/// 图书馆数据加载与统计（步骤二：解析与统计）
///
/// 步骤三在此文件完善异常路径：文件缺失给出友好提示。
///
/// 标注：本文件由 TraeCode（AI）辅助生成，本人已通过 dart run、
/// dart test（正常/异常路径）验证，并逐行核对逻辑。
library;

import 'dart:convert';
import 'dart:io';

import 'book.dart';

/// 异步读取并解析图书数据
///
/// await 的作用：readAsString 是异步 IO，await 让"等待文件读完"期间
/// 事件循环可以去处理其他任务，代码写法却是顺序的，等价于
/// file.readAsString().then((raw) => ...) 的嵌套回调，但无回调地狱。
Future<List<Book>> loadBooks(String path) async {
  final file = File(path);

  // 步骤三（异常路径）：文件缺失不崩溃，抛出带建议的可读异常
  if (!await file.exists()) {
    throw FileSystemException(
        '数据文件不存在: $path（请确认 data/books.json 已放入项目目录）');
  }

  final raw = await file.readAsString();

  final List<dynamic> parsed;
  try {
    parsed = jsonDecode(raw) as List<dynamic>;
  } on FormatException {
    throw FormatException('JSON 语法错误: $path 不是合法的 JSON 数组');
  }

  return parsed
      .map((e) => Book.fromJson((e as Map).cast<String, Object?>()))
      .toList();
}

/* ================= 统计：总数 / 各类目数量 / 借阅量 Top3 ================= */

/// 总数：length 即可，包装成语义化方法
int totalBooks(List<Book> books) => books.length;

/// 各类目数量：fold 按类目累加
Map<String, int> countByCategory(List<Book> books) =>
    books.fold(<String, int>{}, (map, b) {
      map[b.category] = (map[b.category] ?? 0) + 1;
      return map;
    });

/// 借阅量 Top3：拷贝后降序排序，take(3)
List<Book> topByBorrow(List<Book> books, [int n = 3]) {
  final sorted = [...books]..sort((a, b) => b.borrowCount.compareTo(a.borrowCount));
  return sorted.take(n).toList();
}
