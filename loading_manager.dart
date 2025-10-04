import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// This widget is used to show a loading spinner while something is loading
// It overlays the main content with a semi-transparent background and a spinner in the center
class LoadingManager extends StatelessWidget {
  const LoadingManager({Key? key, required this.isLoading, required this.child})
      : super(key: key);
  final bool isLoading;
  final Widget child;
  @override
  Widget build(BuildContext context) {// Build method is called to create the UI of the widget
    // This method is called to build the widget tree
    return Stack(
      children: [
        child,
        isLoading
            ? Container(
                color: Colors.black.withOpacity(0.7),
              )
            : Container(),
        isLoading
            ? const Center(
                child: SpinKitFadingFour(
                  color: Colors.white,
                ),
              )
            : Container(),
      ],
    );
  }
}
