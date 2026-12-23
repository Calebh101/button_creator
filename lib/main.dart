import 'dart:convert';
import 'dart:math';

import 'package:button_list/util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:localpkg_flutter/localpkg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

late final SharedPreferences prefs;

enum PictureMode {
  buttons(1, "Buttons"),
  pills(2, "Pills"),
  ;

  final String name;
  final int id;

  const new(this.id, this.name);
}

enum ColorPreset {
  red(1, "Red", Colors.red),
  pink(2, "Pink", Colors.pink),
  purple(3, "Purple", Colors.purple),
  deepPurple(4, "Deep Purple", Colors.deepPurple),
  indigo(5, "Indigo", Colors.indigo),
  blue(6, "Blue", Colors.blue),
  lightBlue(7, "Light Blue", Colors.lightBlue),
  cyan(8, "Cyan", Colors.cyan),
  teal(9, "Teal", Colors.teal),
  green(10, "Green", Colors.green),
  lightGreen(11, "Light Green", Colors.lightGreen),
  lime(12, "Lime", Colors.lime),
  yellow(13, "Yellow", Colors.yellow),
  amber(14, "Amber", Colors.amber),
  orange(15, "Orange", Colors.orange),
  deepOrange(16, "Deep Orange", Colors.deepOrange),
  brown(17, "Brown", Colors.brown),
  grey(18, "Grey", Colors.grey),
  blueGrey(19, "Blue Grey", Colors.blueGrey),
  black(20, "Black", Colors.black),
  ;

  final int id;
  final String name;
  final Color color;

  const new(this.id, this.name, this.color);

  static ColorPreset lookup(int id) {
    return values.firstWhere((x) => x.id == id);
  }
}

final class Button({
  required this.color,
  required this.description,
}) {
  ColorPreset color;
  String description;

  static Button fromJson(Map input) {
    return .new(color: .lookup(input["color"]), description: input["description"]);
  }

  Map<String, Object?> toJson() {
    return {
      "color": color.id,
      "description": description,
    };
  }
}

final class FullPicture({
  required this.dark,
  required this.mode,
  required this.groupSize,
  required this.heading,
  required final List<Button> buttons,
}) {
  static const double innerSpacing = 10;
  static const double verticalSpacing = 24;
  static const double outerPadding = 24;
  static const double fontSize = 24;

  static const double radius = 80;
  static const double width = 160;

  bool dark;
  PictureMode mode;
  int groupSize;
  String? heading;

  static FullPicture fromJson(Map input) {
    return .new(
      dark: input["dark"],
      mode: .values.firstWhere((x) => x.id == input["mode"]),
      groupSize: input["groupSize"],
      heading: input["heading"],
      buttons: (input["buttons"] as List).mapToList((x) => .fromJson(x)),
    );
  }

  Map<String, Object?> toJson() {
    return {
      "dark": dark,
      "mode": mode.id,
      "groupSize": groupSize,
      "heading": heading,
      "buttons": buttons.mapToList((x) => x.toJson()),
    };
  }

  Widget build({required double size, GlobalKey? key, Color? textColor, Color? backgroundColor}) {
    return RepaintBoundary(
      key: key,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
        ),
        padding: .all(outerPadding),
        child: Column(
          mainAxisSize: .min,
          spacing: verticalSpacing,
          children: [
            if (heading != null) Text(heading!).fontSize(fontSize * size).color(textColor),
            ...buttons.chunk(groupSize).mapToList((group) {
              return Row(
                mainAxisSize: .min,
                crossAxisAlignment: .start,
                children: group.mapToList((button) {
                  return ConstrainedBox(
                    constraints: .new(
                      minWidth: width,
                      maxWidth: width,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: .min,
                        spacing: innerSpacing,
                        children: [
                          switch (mode) {
                            .buttons => ButtonLookingThing(
                              radius: radius * size,
                              color: button.color.color,
                              secondaryColor: textColor,
                            ),
                            .pills => PillLookingThing(
                              length: radius * size,
                              color: button.color.color,
                              secondaryColor: textColor,
                            ),
                          },
                          SelectableText(button.description, textAlign: .center).color(textColor),
                        ],
                      ),
                    ),
                  );
                }),
              );
            }),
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
    picture = tryCatch(() => .fromJson(jsonDecode(prefs.getString("current")!))) ?? .new(
      buttons: [],
      heading: null,
      dark: false,
      groupSize: 3,
      mode: .buttons,
    );

    groupSizeController.text = picture.groupSize.toString();
    headingController.text = picture.heading ?? "";

    super.initState();
  }

  void submit() {
    if (!form.validate()) return;

    setState(() {
      picture.buttons.add(.new(color: currentPreset, description: descController.text));
      descController.text = "";
      edited();
    });
  }

  void edited() {
    final data = jsonEncode(picture.toJson());
    prefs.setString("current", data);
    debugPrint("Saved ${data.length} bytes!");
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
              edited();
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
                  maxLines: null,
                  decoration: .new(
                    labelText: "Heading",
                  ),
                  onChanged: (x) {
                    final value = x.nullIfEmptyTrimmed;

                    setState(() {
                      picture.heading = value;
                      edited();
                    });
                  },
                ),
                if (picture.buttons.length < ColorPreset.values.length)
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
                      IconButton(onPressed: submit, icon: Icon(Icons.send)),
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
                      title: SingleChildScrollView(
                        scrollDirection: .horizontal,
                        child: Row(
                          children: [
                            Text(button.description, softWrap: true),
                            IconButton(onPressed: () async {
                              final result = await showDialog<String>(context: context, builder: (context) {
                                return ButtonDescDialog(button: button);
                              });

                              if (result == null || !context.mounted) return;

                              setState(() {
                                button.description = result;
                              });
                            }, icon: Icon(Icons.edit)),
                          ],
                        ),
                      ),
                      leading: IntrinsicWidth(
                        child: ColorDropdown(
                          currentPreset: button.color,
                          onChanged: (x) {
                            setState(() {
                              button.color = x;
                              edited();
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
                              edited();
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
                      edited();
                    });
                  },
                ),
                Row(
                  mainAxisSize: .min,
                  spacing: 12,
                  children: [
                    IntrinsicWidth(
                      child: DropdownButton<int>(value: picture.mode.id, items: PictureMode.values.mapToList((mode) {
                        return .new(child: Text(mode.name), value: mode.id);
                      }), onChanged: (id) {
                        if (id == null) return;

                        setState(() {
                          picture.mode = .values.firstWhere((x) => x.id == id);
                        });
                      }),
                    ),
                    24.horiz(),
                    IconButton(
                      onPressed: picture.groupSize > 1 ? () {
                        setState(() {
                          picture.groupSize--;
                          groupSizeController.text = picture.groupSize.toString();
                          edited();
                        });
                      } : null,
                      icon: Icon(Icons.arrow_downward),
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
                          if (value == null || value > ColorPreset.values.length) return;

                          setState(() {
                            picture.groupSize = value;
                            edited();
                          });
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: picture.groupSize < ColorPreset.values.length ? () {
                        setState(() {
                          picture.groupSize++;
                          groupSizeController.text = picture.groupSize.toString();
                          edited();
                        });
                      } : null,
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                ),
                picture.build(
                  size: 1,
                  key: key,
                  textColor: picture.dark ? Colors.white : Colors.black,
                  backgroundColor: picture.dark ? Color.fromARGB(255, 36, 36, 36) : Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ButtonDescDialog extends StatefulWidget {
  final Button button;
  const new({super.key, required this.button});

  @override
  State<ButtonDescDialog> createState() => _ButtonDescDialogState();
}

class _ButtonDescDialogState extends State<ButtonDescDialog> {
  final TextEditingController controller = .new();

  Button get button => widget.button;

  @override
  void initState() {
    controller.text = button.description;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Edit ${button.color.name} Button"),
      content: TextFormField(
        controller: controller,
        onChanged: (_) {
          setState(() {});
        },
      ),
      actions: [
        TextButton(onPressed: () {
          context.navigator.pop();
        }, child: Text("Cancel")),
        TextButton(onPressed: controller.text.isNotEmpty ? () {
          context.navigator.pop(controller.text);
        } : null, child: Text("OK")),
      ],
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
    return DropdownButtonFormField<int>(
      initialValue: currentPreset.id,
      decoration: .new(labelText: "Color"),
      items: ColorPreset.values.mapToList((preset) {
        return .new(child: Row(
          mainAxisSize: .min,
          spacing: spacing,
          children: [
            Container(
              width: circleRadius,
              height: circleRadius,
              decoration: BoxDecoration(
                color: preset.color,
                shape: .circle,
              ),
            ),
            Text(preset.name),
          ],
        ), value: preset.id);
      }),
      onChanged: (x) {
        if (x == null) return;
        onChanged?.call(.lookup(x));
      },
      validator: (x) {
        if (x == null) return "Select a color";
        return null;
      },
    );
  }
}

class ButtonLookingThing extends StatelessWidget {
  final double radius;
  final Color? color;
  final Color? secondaryColor;

  const new({super.key, required this.radius, this.color, this.secondaryColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius,
      height: radius,
      decoration: BoxDecoration(
        color: color,
        shape: .circle,
        boxShadow: secondaryColor == null ? null : [
          BoxShadow(
            color: secondaryColor!,
            offset: Offset(0, 3),
            blurRadius: 2,
          ),
        ],
      ),
    );
  }
}

class PillLookingThing extends StatelessWidget {
  final double length;
  final double ratio;
  final Color? color;
  final Color? secondaryColor;

  const new({super.key, required this.length, this.ratio = 0.5, this.color, this.secondaryColor});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: pi / 6,
      child: Container(
        width: length * ratio,
        height: length,
        decoration: BoxDecoration(
          color: color,
          borderRadius: .circular(length * 0.3),
          boxShadow: secondaryColor == null ? null : [
            BoxShadow(
              color: secondaryColor!,
              offset: Offset(0, 3),
              blurRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
