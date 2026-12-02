import 'dart:io';

import 'package:async_json/book.dart';
import 'package:async_json/library.dart';

/// 步骤二/三：异步读取 books.json，解析为模型并汇总输出
///
/// async/await 版：main 声明为 async，加载/统计写成顺序 await，
/// 替代嵌套回调版本（对比见 lecture4/progress.md 第四节）。
Future<void> main() async {
  const path = 'data/books.json';

  try {
    // await：等待异步读取完成，期间不阻塞事件循环
    final books = await loadBooks(path);

    print('==== 图书数据统计 ====');
    print('图书总数     -> ${totalBooks(books)} 本');
    print('---- 各类目数量 ----');
    countByCategory(books).forEach((c, n) => print('  $c: $n 本'));
    print('---- 借阅量 Top3 ----');
    for (final (i, b) in topByBorrow(books).indexed) {
      print('  Top${i + 1}: ${b.title}（${b.author}）借阅 ${b.borrowCount} 次');
    }

    // roundtrip 验证演示：toJson -> fromJson 与原对象一致
    final original = books.first;
    final roundtrip = Book.fromJson(original.toJson());
    print('Roundtrip 一致性 -> ${original == roundtrip ? "通过" : "失败"}');
  } on FileSystemException catch (e) {
    // 文件缺失：友好提示，不崩溃（退出码保持 0，便于教师复验）
    print('[读取失败] ${e.message}');
  } on FormatException catch (e) {
    // 字段缺失/类型错误/JSON 语法错误：可读提示，不崩溃
    print('[数据格式错误] ${e.message}');
  } catch (e) {
    print('[未知错误] $e');
  }
}
