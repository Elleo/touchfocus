import 'package:flutter/material.dart';

void main() {
    runApp(const TouchFocusApp());
}

class TouchFocusApp extends StatelessWidget {
    const TouchFocusApp({super.key});

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Touch Focus Demo',
            showSemanticsDebugger: false,
            theme: ThemeData(
                colorScheme: .fromSeed(seedColor: Colors.deepPurple),
                textTheme: Theme.of(context).textTheme.apply(
                    fontSizeFactor: 1.5,
                ),
            ),
            home: const TouchFocusPage(title: 'Touch Focus Demo'),
        );
    }
}

class TouchFocusPage extends StatefulWidget {
    const TouchFocusPage({super.key, required this.title});

    final String title;

    @override
    State<TouchFocusPage> createState() => _TouchFocusPageState();
}

class _TouchFocusPageState extends State<TouchFocusPage> {
    final GlobalKey labelKey = GlobalKey();
    Rect? labelRect;
    bool labelFocused = false;
    final GlobalKey buttonKey = GlobalKey();
    Rect? buttonRect;
    bool buttonFocused = false;

    Rect? getWidgetBounds(GlobalKey key) {
        RenderBox? box = key.currentContext?.findRenderObject() as RenderBox?;
        Offset? position = box?.localToGlobal(Offset.zero);
        if (position != null && box != null) {
            return Rect.fromLTWH(position.dx, position.dy, box.size.width, box.size.height);
        }
        return null;
    }

    void updateBounds() {
        labelRect = getWidgetBounds(labelKey);
        buttonRect = getWidgetBounds(buttonKey);
    }

    @override
    void initState() {
        super.initState();
    }

    @override
    Widget build(BuildContext context) {
        return Listener (
            onPointerMove: (PointerEvent details) {
                if(buttonRect?.contains(details.position) ?? false) {
                    setState(() {
                        print("Button focused");
                        buttonFocused = true;
                        labelFocused = false;
                    });                    
                } else if(labelRect?.contains(details.position) ?? false) {
                    setState(() {
                        print("Label focused");
                        labelFocused = true;
                        buttonFocused = false;
                    });
                } else {
                    setState(() {
                        labelFocused = false;
                        buttonFocused = false;
                    });
                }
            },
            child: Scaffold(
                appBar: AppBar(
                    backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                    title: Text(widget.title),
                ),
                body: Center(
                    child: Semantics(
                        enabled: true,
                        container: true,
                        focused: labelFocused,
                        child: Column(
                            mainAxisAlignment: .center,
                            children: [
                                Semantics(
                                    key: labelKey,
                                    container: true,
                                    focused: labelFocused,
                                    child: const Text('This is a simple text label')),
                                const SizedBox(height: 50),
                                Semantics(
                                    key: buttonKey,
                                    container: true,
                                    focused: buttonFocused,
                                    label: "Update bounds button",
                                    child: ElevatedButton(
                                        child: const Text("Update bounds"),
                                        onPressed: () {
                                            setState(() {
                                                updateBounds();
                                            });
                                        }
                                    )
                                )
                            ],
                        )
                    ),
                ),
            )
        );
    }
}
