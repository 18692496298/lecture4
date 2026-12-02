import 'dart:io';

import 'package:async_json/book.dart';
import 'package:async_json/library.dart';
import 'package:test/test.dart';

/// async_json 测试套件
/// 正常路径：解析 + 三类统计 + roundtrip 一致性
/// 异常路径：文件缺失 / 字段缺失 / 类型错误（对应自主实践第 3 项）
void main() {
  group('正常路径', () {
    test('loadBooks 解析 10 条图书数据', () async {
      final books = await loadBooks('data/books.json');
      expect(books, hasLength(10));
      expect(books.first.title, 'Dart 语言基础');
    });

    test('统计：总数 / 各类目数量 / 借阅 Top3', () async {
      final books = await loadBooks('data/books.json');

      expect(totalBooks(books), 10);
      expect(countByCategory(books)['编程语言'], 2);
      expect(countByCategory(books).length, 5);

      final top = topByBorrow(books);
      expect(top, hasLength(3));
      expect(top[0].borrowCount, 51);
      expect(top[0].title, '深入浅出 Dart 异步');
    });

    test('roundtrip：toJson -> fromJson 与原对象一致', () async {
      final books = await loadBooks('data/books.json');
      final original = books[3];
      final roundtrip = Book.fromJson(original.toJson());
      expect(roundtrip, equals(original));
    });
  });

  group('异常路径', () {
    test('文件缺失 -> FileSystemException 且提示含建议', () async {
      await expectLater(
        loadBooks('data/不存在.json'),
        throwsA(
          isA<FileSystemException>().having(
            (e) => e.message,
            'message',
            contains('请确认 data/books.json'),
          ),
        ),
      );
    });

    test('字段缺失 -> FormatException 且报出字段名', () async {
      expect(
        () => Book.fromJson({'id': 'B001'}), // 缺 title/author/... 全部字段
        throwsA(isA<FormatException>().having(
          (e) => e.message, 'message', contains('字段缺失: "title"'),
        )),
      );
    });

    test('类型错误 -> FormatException 且报出实际类型', () async {
      expect(
        () => Book.fromJson({
              'id': 'B001',
              'title': 't',
              'author': 'a',
              'category': 'c',
              'borrowCount': '五十一', // 类型错误：应为 int
            }),
        throwsA(isA<FormatException>().having(
          (e) => e.message, 'message', contains('应为 int，实际为 String'),
        )),
      );
    });
  });
}
