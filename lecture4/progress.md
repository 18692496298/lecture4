# 第4课进度报告：Dart 异步与 JSON 解析（async_json）

> 课程：移动应用软件开发实训 · 2026秋　姓名：姚文婷　日期：2026-12-02
> 仓库：https://github.com/18692496298/lecture4 （本报告位于 `lecture4/progress.md`，代码位于仓库根目录）
> 项目：`async_json`（异步 IO + JSON 解析 + 统计）
> 说明：本项目由 TraeCode（AI）辅助生成代码与报告框架，本人完成运行验证、调试与核对（AI 使用详情见第七节）。

## 一、任务理解

按文档要求完成"案例复现：JSON 数据异步加载与处理"三步，每步一次 git 提交：
1. 准备数据与依赖：`dart create async_json`、`dart pub add path`、`books.json` 放入 `data/`；
2. 解析与统计：`Future<List<Book>> loadBooks()` 异步读取解析为模型，输出总数/各类目数量/借阅 Top3；
3. 异常路径与测试：`test/` 下正常+异常用例，`dart test` 全绿；文件缺失不崩溃、字段缺失/类型错误可读提示。
同时完成自主实践 5 项并把问题回答写入 `lecture4/answers.md`。

## 二、环境与工具

- Windows + Dart SDK 3.9.2（Flutter 自带）；编辑器 TraeCode
- 运行目标：命令行 `dart run`（不涉及模拟器/真机）；包镜像 pub.flutter-io.cn
- 依赖：`path ^1.9.0`（dart pub add 自动选最新兼容版）

## 三、过程记录

1. `dart create async_json --template console`，`dart pub add path` 成功（pubspec.lock 生成）；手工创建 `data/books.json`（10 本书、5 个类目）→ 提交 797c3a7；
2. 步骤二：编写 `lib/book.dart`（Book 模型 + reqStr/reqInt 取值工具 + toJson）与 `lib/library.dart`（loadBooks + 3 个统计函数）、`bin/async_json.dart`（async main 顺序 await）；`dart run` 输出正确 → 提交 0a821b1；
3. 步骤三：替换模板测试为 6 用例套件；临时改名 books.json 实测文件缺失路径后恢复；`dart test` 6/6 全绿、`dart analyze` No issues → 提交 bfaa14a；
4. 撰写本报告与 answers.md 存入 lecture4/。

## 四、关键代码

**(1) async/await 版数据加载**（AI 生成 + 本人验证）：

```dart
Future<List<Book>> loadBooks(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw FileSystemException('数据文件不存在: $path（请确认 data/books.json 已放入项目目录）');
  }
  final raw = await file.readAsString();
  final List<dynamic> parsed;
  try {
    parsed = jsonDecode(raw) as List<dynamic>;
  } on FormatException {
    throw FormatException('JSON 语法错误: $path 不是合法的 JSON 数组');
  }
  return parsed.map((e) => Book.fromJson((e as Map).cast<String, Object?>())).toList();
}
```

**(2) 等价回调写法**（改写自上面的 loadBooks 主体，用于对比说明）：

```dart
file.readAsString().then((raw) {
  final parsed = jsonDecode(raw) as List<dynamic>;
  return parsed.map((e) => Book.fromJson((e as Map).cast<String, Object?>())).toList();
}).catchError((e) { /* 错误处理被拆散在各层回调里 */ });
```

**验证方式**：两个版本对同一数据文件输出完全一致（10 本/5 类目/Top3 相同）；回调版在"解析失败"分支里需要手动区分 IO 错误与格式错误，层级一多就是回调地狱，而 async 版用 try/catch 一层捕获——这正是我把 main 定为 async 版的原因。

## 五、检查点结果

- [x] 步骤一/二/三各一次提交，说明清晰（git log：797c3a7 / 0a821b1 / bfaa14a）
- [x] `dart run` 正确输出总数、各类目数量、借阅 Top3（手算核对：平均类目 2 本、Top1=51）
- [x] `dart test` 全绿（6/6：正常 3 + 异常 3）
- [x] 文件缺失/字段缺失/类型错误均为可读提示，进程不崩溃

## 六、问题与调试记录

**问题 1：模板测试报 `Target of URI doesn't exist: 'package:async_json/async_json.dart'`。**
定位：`dart create` 生成的模板测试引用默认库文件 `lib/async_json.dart`，被我删除后 URI 悬空。解决：步骤三用真实测试套件整体替换模板文件，`dart analyze` 随即 No issues found。

**问题 2：`bin/async_json.dart` 报 `Book isn't defined`。**
定位：library.dart 只 import 了 book.dart 而未导出，bin 直接用 Book 需要自己的 import。解决：bin 增加 `import 'package:async_json/book.dart';`。教训：Dart 的 import 不会传递——A import B，不代表用 A 的文件自动获得 B 的符号。

## 七、AI 使用记录

| # | 使用点 | 指令摘要 | 验证方式 |
|---|--------|----------|----------|
| 1 | 项目脚手架与数据 | 创建 async_json，加 path 依赖，造 10 本书 5 类目数据 | pubspec.lock 确认依赖落盘；数据结构人工核对 |
| 2 | Book 模型与解析 | fromJson 全字段模型化，缺字段/类型错误抛中文 FormatException | dart test 异常 3 用例逐条验证提示文案 |
| 3 | 统计与展示 | fold 统计类目、sort+take 取 Top3、roundtrip 相等性验证 | 与手算结果逐一比对（见第五节） |
| 4 | 测试与报告框架 | 生成 6 用例与 progress.md/answers.md 框架 | dart test 全绿；报告内容按实际过程改写 |

**声明**：以上代码均由 AI 辅助生成、本人逐行核对并运行验证，对提交内容负责。

## 八、证据截图

（运行 `dart run` / `dart test` / `git log --oneline` 的控制台截图粘贴处）
- 截图 1：`dart run` 统计输出（总数/各类目/Top3/Roundtrip 通过）
- 截图 2：`dart test` 6/6 All tests passed
- 截图 3：`git log --oneline` 三次提交
- 截图 4：文件缺失时 `[读取失败] 数据文件不存在...`（已实测：临时改名后运行，随后恢复）

## 九、自评

- ①依赖添加：完成（path 入 dependencies，pubspec.lock 提交）
- ②异步加载：完成（Future<List<Book>>，exists 预检 + existsSync 差异见 answers.md Q3）
- ③解析与统计：完成（三类统计 + roundtrip 一致性验证通过）
- ④异常路径：完成（文件缺失/字段缺失/类型错误三类，全部可读提示不崩溃，6 用例覆盖）
- ⑤三次提交：完成（说明与步骤一一对应）

## 十、一句话收获与下一步计划

收获：`await` 的本质是"让出事件循环"而不是"阻塞线程"——文件读取期间其他消息仍可被处理；以及 Dart import 不传递、跨文件符号必须各自 import。
下一步计划：预习 Stream 与 JSON 流式解析，尝试把 books.json 换成网络接口（http 包）并加上超时与重试。
