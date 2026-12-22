import 'dart:convert';

import 'package:button_list/util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:localpkg_flutter/localpkg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

late final SharedPreferences prefs;

final class const ColorPreset({
  required final Color color,
}) {
  static ColorPreset fromJson(Map input) {
    return .new(color: .fromARGB(
      input["a"],
      input["r"],
      input["g"],
      input["b"],
    ));
  }

  Map<String, Object?> toJson() {
    return {
      "a": color.a,
      "r": color.r,
      "g": color.g,
      "b": color.b,
    };
  }

  static const ColorPreset red = .new(color: Colors.red);
  static const ColorPreset pink = .new(color: Colors.pink);
  static const ColorPreset purple = .new(color: Colors.purple);
  static const ColorPreset deepPurple = .new(color: Colors.deepPurple);
  static const ColorPreset indigo = .new(color: Colors.indigo);
  static const ColorPreset blue = .new(color: Colors.blue);
  static const ColorPreset lightBlue = .new(color: Colors.lightBlue);
  static const ColorPreset cyan = .new(color: Colors.cyan);
  static const ColorPreset teal = .new(color: Colors.teal);
  static const ColorPreset green = .new(color: Colors.green);
  static const ColorPreset lightGreen = .new(color: Colors.lightGreen);
  static const ColorPreset lime = .new(color: Colors.lime);
  static const ColorPreset yellow = .new(color: Colors.yellow);
  static const ColorPreset amber = .new(color: Colors.amber);
  static const ColorPreset orange = .new(color: Colors.orange);
  static const ColorPreset deepOrange = .new(color: Colors.deepOrange);
  static const ColorPreset brown = .new(color: Colors.brown);
  static const ColorPreset grey = .new(color: Colors.grey);
  static const ColorPreset blueGrey = .new(color: Colors.blueGrey);
  static const ColorPreset black = .new(color: Colors.black);

  static const Map<ColorPreset, String> options = {
    .red: "Red",
    .pink: "Pink",
    .purple: "Purple",
    .deepPurple: "Deep Purple",
    .indigo: "Indigo",
    .blue: "Blue",
    .lightBlue: "Light Blue",
    .cyan: "Cyan",
    .teal: "Teal",
    .green: "Green",
    .lightGreen: "Light Green",
    .lime: "Lime",
    .yellow: "Yellow",
    .amber: "Amber",
    .orange: "Orange",
    .deepOrange: "Deep Orange",
    .brown: "Brown",
    .grey: "Grey",
    .blueGrey: "Blue Grey",
    .black: "Black",
  };
}

final class Button({
  required this.color,
  required this.description,
}) {
  ColorPreset color;
  String description;

  static Button fromJson(Map input) {
    return .new(color: .fromJson(input["color"]), description: input["description"]);
  }

  Map<String, Object?> toJson() {
    return {
      "color": color.toJson(),
      "description": description,
    };
  }
}

final class FullPicture({
  required this.dark,
  required this.groupSize,
  required final List<Button> buttons,
}) {
  bool dark;
  int groupSize;

  static const double radius = 80;
  static const double innerSpacing = 10;

  static const double width = 160;
  static const double minHeight = 160;

  static FullPicture fromJson(Map input) {
    return .new(
      dark: input["dark"],
      groupSize: input["groupSize"],
      buttons: (input["buttons"] as List).mapToList((x) => .fromJson(x)),
    );
  }

  Map<String, Object?> toJson() {
    return {
      "dark": dark,
      "groupSize": groupSize,
      "buttons": buttons.mapToList((x) => x.toJson()),
    };
  }

  Widget build({required double size, GlobalKey? key, Color? textColor, Color? backgroundColor, String? heading}) {
    return RepaintBoundary(
      key: key,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
        ),
        padding: .all(24),
        child: Column(
          mainAxisSize: .min,
          children: [
            if (heading != null) Text(heading).fontSize(24 * size).color(textColor),
            Column(
              mainAxisSize: .min,
              children: buttons.chunk(groupSize).mapToList((group) {
                return Row(
                  mainAxisAlignment: .center,
                  mainAxisSize: .min,
                  children: group.mapToList((button) {
                    return ConstrainedBox(
                      constraints: .new(
                        minWidth: width,
                        maxWidth: width,
                        minHeight: minHeight,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: .min,
                          spacing: innerSpacing,
                          children: [
                            Container(
                              width: radius * size,
                              height: radius * size,
                              decoration: BoxDecoration(
                                color: button.color.color,
                                shape: .circle,
                              ),
                            ),
                            SelectableText(button.description, textAlign: .center).color(textColor),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await .getInstance();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: .light(),
      darkTheme: .dark(),
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late FullPicture picture;
  ColorPreset currentPreset = .red;

  final headingController = TextEditingController();
  final descController = TextEditingController();
  final groupSizeController = TextEditingController();

  final key = GlobalKey();
  final form = FormKey();

  @override
  void initState() {
    picture = tryCatch(() => .fromJson(jsonDecode(prefs.getString("current")!))) ?? .new(buttons: [], dark: false, groupSize: 3);
    groupSizeController.text = picture.groupSize.toString();
    super.initState();
  }

  void submit() {
    if (!form.validate()) return;

    setState(() {
      picture.buttons.add(.new(color: currentPreset, description: descController.text));
      descController.text = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Buttons"),
        actions: [
          IconButton(onPressed: () {
            setState(() {
              picture.dark = !picture.dark;
            });
          }, icon: Icon(picture.dark ? Icons.wb_sunny_rounded : Icons.nightlight)),
          if (picture.buttons.isNotEmpty)
          IconButton(onPressed: () async {
            final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 3.0);
            final data = await image.toByteData(format: .png);

            if (data == null) {
              if (!context.mounted) return;
              showSnackBar(context, "We couldn't generate an image.");
              return;
            }

            await SharePlus.instance.share(
              .new(
                files: [
                  .fromData(
                    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
                    mimeType: 'image/png',
                  ),
                ],
                fileNameOverrides: ['buttons.png'],
              ),
            );
          }, icon: Icon(Icons.share)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: .min,
              spacing: 12,
              children: [
                TextField(
                  controller: headingController,
                  decoration: .new(
                    labelText: "Heading",
                  ),
                  onChanged: (_) {
                    setState(() {});
                  },
                ),
                if (picture.buttons.length < ColorPreset.options.length)
                Form(
                  key: form,
                  child: Row(
                    children: [
                      IntrinsicWidth(
                        child: ColorDropdown(
                          currentPreset: currentPreset,
                          onChanged: (x) {
                            setState(() {
                              currentPreset = x;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: descController,
                          decoration: .new(labelText: "Description"),
                          validator: (x) {
                            if (x?.isEmptyTrimmed ?? true) return "Enter a description";
                            return null;
                          },
                          onFieldSubmitted: (_) => submit(),
                        ),
                      ),
                      IconButton(onPressed: submit, icon: Icon(Icons.add)),
                    ],
                  ),
                ),
                ReorderableListView.builder(
                  shrinkWrap: true,
                  buildDefaultDragHandles: false,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: picture.buttons.length,
                  itemBuilder: (context, i) {
                    final button = picture.buttons[i];

                    return ListTile(
                      key: ObjectKey(button),
                      title: SelectableText(button.description),
                      leading: IntrinsicWidth(
                        child: ColorDropdown(
                          currentPreset: button.color,
                          onChanged: (x) {
                            setState(() {
                              button.color = x;
                            });
                          },
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: .min,
                        children: [
                          IconButton(onPressed: () {
                            setState(() {
                              picture.buttons.removeAt(i);
                            });
                          }, icon: Icon(Icons.delete), color: Colors.red),
                          ReorderableDragStartListener(
                            index: i,
                            child: Icon(Icons.drag_indicator),
                          ),
                        ],
                      ),
                    );
                  },
                  onReorderItem: (oldI, newI) {
                    setState(() {
                      picture.buttons.insert(newI, picture.buttons.removeAt(oldI));
                    });
                  },
                ),
                picture.build(
                  size: 1,
                  key: key,
                  heading: headingController.text.nullIfEmptyTrimmed,
                  textColor: picture.dark ? Colors.white : Colors.black,
                  backgroundColor: picture.dark ? Color.fromARGB(255, 36, 36, 36) : Colors.white,
                ),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: groupSizeController,
                    decoration: .new(
                      labelText: "Row Size",
                    ),
                    onChanged: (x) {
                      final value = int.tryParse(x);
                      if (value == null || value > ColorPreset.options.length) return;

                      setState(() {
                        picture.groupSize = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ColorDropdown extends StatelessWidget {
  static const double circleRadius = 24;
  static const double spacing = 10;

  final ColorPreset currentPreset;
  final void Function(ColorPreset option)? onChanged;

  const new({super.key, required this.currentPreset, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: ColorPreset.options[currentPreset],
      decoration: .new(labelText: "Color"),
      items: ColorPreset.options.mapToList((k, v) {
        return .new(child: Row(
          mainAxisSize: .min,
          spacing: spacing,
          children: [
            Container(
              width: circleRadius,
              height: circleRadius,
              decoration: BoxDecoration(
                color: k.color,
                shape: .circle,
              ),
            ),
            Text(v),
          ],
        ), value: v);
      }),
      onChanged: (x) {
        onChanged?.call(ColorPreset.options.entries.firstWhere((y) => y.value == x).key);
      },
      validator: (x) {
        if (x == null) return "Select a color";
        return null;
      },
    );
  }
}
