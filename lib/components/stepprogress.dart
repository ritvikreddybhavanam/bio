import 'package:flutter/material.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';

class StepProgressDemo extends StatefulWidget {
  @override
  _StepProgressDemoState createState() => _StepProgressDemoState();
}

class _StepProgressDemoState extends State<StepProgressDemo> {
  int currentStep = 1;
  final int totalSteps = 4;

  PageController controller = PageController();

  void nextStep() {
    if (currentStep < totalSteps) {
      setState(() => currentStep++);
      controller.animateToPage(
        currentStep - 1,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      setState(() => currentStep--);
      controller.animateToPage(
        currentStep - 1,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Step Progress Example")),
      body: Column(
        children: [
          SizedBox(height: 30),

          /// STEP PROGRESS BAR
          StepProgressIndicator(
            totalSteps: totalSteps,
            currentStep: currentStep,
            selectedColor: Colors.blue,
            unselectedColor: Colors.grey.shade300,
            size: 8,
            roundedEdges: Radius.circular(8),
          ),

          SizedBox(height: 30),

          /// PAGE VIEW
          Expanded(
            child: PageView(
              controller: controller,
              physics: NeverScrollableScrollPhysics(),
              children: [
                Center(child: Text("Step 1 Page")),
                Center(child: Text("Step 2 Page")),
                Center(child: Text("Step 3 Page")),
                Center(child: Text("Step 4 Page")),
              ],
            ),
          ),

          /// BUTTONS
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(onPressed: previousStep, child: Text("Previous")),
                ElevatedButton(onPressed: nextStep, child: Text("Next")),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
