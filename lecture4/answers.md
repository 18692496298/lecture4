# 第4课自主实践问题回答（async_json）

> 对应《移动作业四》自主实践 5 项的问答部分。代码证据见 `async_json` 仓库与 `progress.md`。

## Q1：async/await 与 .then() 回调的区别

**结论：执行结果可以完全等价，但代码结构与错误处理方式差别巨大。**

- `await` 把异步调用写在顺序语句里，编译器自动生成状态机；`.then()` 链每一步都是新回调，嵌套一深就是"回调地狱"，业务顺序和代码顺序开始分叉。
- 错误处理：async 版用一层 `try/catch` 捕获整条链上任意位置的异常；回调版要靠每层 `.then` 的第二个参数或末尾 `.catchError`，错误路径被打散。
- 我的等价改写（两版对同一文件输出一致）：

```dart
// async 版：顺序直观
final raw = await file.readAsString();
final books = parse(raw);

// 回调版：逻辑相同，但错误处理分散
file.readAsString().then((raw) => parse(raw))
    .catchError((e) => print('失败: $e'));
```

**验证**：两个版本 `dart run` 输出一致（10 本/5 类目/Top3 相同）；故意制造解析错误时，async 版一个 catch 就定位到原因。

## Q2：Future<List<Book>> 与 List<Book> 的区别

- `List<Book>` 是"已经到手的一组书"，同步就能遍历。
- `Future<List<Book>>` 是"未来才会有的一组书"——现在只是凭证，数据在事件循环完成 IO 后才被填充。
- 取值方式：`await`（拿到 List 后继续顺序执行）或 `.then((books) => ...)`（注册回调）。直接把 Future 当 List 用（如 `books.length`）会编译报错，必须先 await。

## Q3：await 可以放在哪些位置

| 位置 | 写法 | 特点 |
|------|------|------|
| 赋值右侧 | `final books = await loadBooks(path);` | 最常用，拿到结果再继续 |
| 返回值 | `return await file.readAsString();` | 等价于直接 `return future;`（后者少一次微任务跳转） |
| 条件表达式 | `if (!await file.exists())` | 我的代码实际用法：存在性预检 |
| 传参 | `print(await nextLine());` | 可行但降低可读性 |

限制：await 只能出现在 `async`（或 `async*`）函数体内；顶层 main 也可以声明为 `async`（本项目 main 即是）。同步函数里写 await 直接编译错误。

## Q4：JSON 解析失败的处理

`jsonDecode` 对非法文本抛 `FormatException`，但"合法 JSON 但业务数据坏了"它管不着，所以我在两层做了防御：

1. **语法层**：`jsonDecode(raw)` 包 try/catch，捕获后转译成 `'JSON 语法错误: $path 不是合法的 JSON 数组'`；
2. **字段层**（`Book.reqStr/reqInt`）：字段缺失→`字段缺失: "title"（id=B001 的数据不完整）`；类型错误→`"borrowCount" 应为 int，实际为 String（值: 五十一）`——错误信息能直接定位到哪本书哪个字段。
3. **验证**：3 个异常测试用例全绿；`data/不存在.json` 实测输出 `[读取失败] 数据文件不存在...`，进程退出码 0 不崩溃。

## Q5：roundtrip 验证

对解析出的 Book 做 `toJson()` 再 `fromJson()`，断言与原对象 `==` 相等：

```dart
final roundtrip = Book.fromJson(original.toJson());
print('Roundtrip 一致性 -> ${original == roundtrip ? "通过" : "失败"}');
```

需要给 Book 实现 `==`/`hashCode`（逐字段比较），否则默认引用相等必失败。本项目 10 本书全部通过（dart run 输出"通过"，测试用例独立断言）。若字段有可空/默认值，roundtrip 还能暴露"解析时被静默吞掉的字段"。

## Q6：path 包的角色

path 是 Dart 官方的**纯路径运算库**——只做字符串层面的路径拼接/拆分/规范化，**不触碰文件系统**（读写文件是 dart:io 的 File）。因此它能跨平台：Windows 反斜杠与 POSIX 正斜杠由它按当前平台自动适配。

```dart
final dataPath = p.join(Directory.current.path, 'data', 'books.json');
// Windows -> D:\...\async_json\data\books.json
```

## Q7：join 与手动字符串拼接

手动拼 `'dir' + '\\' + 'file.json'` 三个坑：①分隔符写死，换平台即错；②重复分隔符（`dir\` + `\file`）产生 `\\`；③ 目录以 `/` 结尾时再拼一次出错。`p.join()` 按平台选分隔符、自动去重、处理结尾斜杠。本项目 main 中的数据路径即用 join 构造。

## Q8：异步与 IO 的一句话总结

**async/await 让"等待 IO"的写法回到同步代码的直觉，同时不阻塞事件循环**——`await file.readAsString()` 期间线程在处理其他消息，代码却像顺序脚本一样好读；JSON 解析的健壮性取决于"语法错误"之外你是否防御了"合法但残缺"的数据，这正是 fromJson 层逐字段校验的价值。
