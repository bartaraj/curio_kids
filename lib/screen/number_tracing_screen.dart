// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'dart:ui';
// import 'dart:math';

// // =======================================================
// // NEW: Tracing Status
// // =======================================================
// enum TraceStatus {
//   idle, // Before tracing starts
//   inProgress, // Currently drawing, and within tolerance
//   success, // Tracing complete and correct
//   failure, // Tracing complete but incorrect, or strayed too far
// }

// // =======================================================
// // CUSTOM PAINTER FOR THE TRACING LAYER
// // =======================================================
// class TracePainter extends CustomPainter {
//   final int numberToDraw;
//   final List<Offset?> userPoints;
//   final TraceStatus status;

//   TracePainter(this.numberToDraw, this.userPoints, this.status);

//   @override
//   void paint(Canvas canvas, Size size) {
//     // 1. Template Paint
//     final templatePaint = Paint()
//       ..color = Colors.blueGrey.shade200
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 35.0
//       ..strokeCap = StrokeCap.round;

//     // 2. User Path Color based on Status
//     Color userColor;
//     if (status == TraceStatus.success) {
//       userColor = Colors.green.shade600;
//     } else if (status == TraceStatus.failure) {
//       userColor = Colors.red.shade600;
//     } else {
//       userColor = Colors.blue.shade700;
//     }

//     final userPaint = Paint()
//       ..color = userColor
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 35.0
//       ..strokeCap = StrokeCap.round;

//     // 3. Template Path for '6' (unchanged)
//     if (numberToDraw == 6) {
//       final path = Path();
//       path.moveTo(size.width * 0.65, size.height * 0.1);
//       path.cubicTo(
//         size.width * 0.15,
//         size.height * 0.1,
//         size.width * 0.15,
//         size.height * 0.9,
//         size.width * 0.5,
//         size.height * 0.9,
//       );
//       path.arcToPoint(
//         Offset(size.width * 0.65, size.height * 0.5),
//         radius: const Radius.circular(80),
//         clockwise: false,
//       );

//       canvas.drawPath(path, templatePaint);

//       // Draw starting/guide dots
//       _drawDot(canvas, size, const Offset(0.65, 0.12), Colors.white);
//       _drawDot(canvas, size, const Offset(0.35, 0.65), Colors.white);
//     }

//     // 4. Draw User's Path
//     for (int i = 0; i < userPoints.length - 1; i++) {
//       if (userPoints[i] != null && userPoints[i + 1] != null) {
//         canvas.drawLine(userPoints[i]!, userPoints[i + 1]!, userPaint);
//       }
//     }
//   }

//   void _drawDot(Canvas canvas, Size size, Offset unitOffset, Color color) {
//     canvas.drawCircle(
//       Offset(size.width * unitOffset.dx, size.height * unitOffset.dy),
//       15.0,
//       Paint()..color = color,
//     );
//   }

//   @override
//   bool shouldRepaint(covariant TracePainter oldDelegate) {
//     // Repaint when points or status changes
//     return oldDelegate.userPoints != userPoints || oldDelegate.status != status;
//   }
// }

// // =======================================================
// // MAIN SCREEN IMPLEMENTATION
// // =======================================================
// class NumberTracingScreen extends StatefulWidget {
//   const NumberTracingScreen({super.key});

//   @override
//   State<NumberTracingScreen> createState() => _NumberTracingScreenState();
// }

// class _NumberTracingScreenState extends State<NumberTracingScreen> {
//   final int _currentNumber = 6;
//   List<Offset?> _points = [];
//   TraceStatus _traceStatus = TraceStatus.idle;

//   // Define the starting area and general path width tolerance
//   final Offset _startPointUnit = const Offset(0.65, 0.12);
//   double _startTolerance = 0.05;
//   double _pathTolerance = 0.15; // Rough tolerance (15% of width/height)

//   // NOTE: In a real app, this function would use geometry to check the
//   // distance of the point to the actual curve's path.
//   // This is a simplified check for demonstration.
//   bool _isPointOnRoughPath(Offset point, Size size) {
//     // Check if the point is generally in the middle-left area where '6' is drawn
//     final midX = size.width * 0.5;
//     final midY = size.height * 0.5;
//     final halfToleranceX = size.width * _pathTolerance / 2;
//     final halfToleranceY = size.height * _pathTolerance / 2;

//     return point.dx > (midX - size.width * 0.3) &&
//         point.dx < (midX + size.width * 0.2) &&
//         point.dy > (midY - size.height * 0.4) &&
//         point.dy < (midY + size.height * 0.4);
//   }

//   bool _checkFinalAccuracy(Size size) {
//     // Final check for a more robust result
//     final drawnSegments = _points.where((p) => p != null).length;

//     // Check 1: Must have a decent number of segments
//     if (drawnSegments < 30) return false;

//     // Check 2: Simple End point check (Must finish somewhere near the loop closure)
//     final lastPoint = _points.lastWhere((p) => p != null, orElse: () => null);
//     if (lastPoint == null) return false;

//     final endX = size.width * 0.65;
//     final endY = size.height * 0.5;

//     // Distance between last point and the loop closure point
//     final distance = sqrt(
//       pow(lastPoint.dx - endX, 2) + pow(lastPoint.dy - endY, 2),
//     );

//     // If the last point is within a tolerance radius (e.g., 50 pixels)
//     return distance < 50;
//   }

//   void _onPanStart(DragStartDetails details, BoxConstraints constraints) {
//     final position = details.localPosition;
//     final size = constraints.biggest;

//     final startX = size.width * _startPointUnit.dx;
//     final startY = size.height * _startPointUnit.dy;
//     final toleranceX = size.width * _startTolerance;
//     final toleranceY = size.height * _startTolerance;

//     // Check if starting point is within the tolerance area
//     if (position.dx > startX - toleranceX &&
//         position.dx < startX + toleranceX &&
//         position.dy > startY - toleranceY &&
//         position.dy < startY + toleranceY) {
//       setState(() {
//         _traceStatus = TraceStatus.inProgress;
//         _points = [position];
//       });
//       HapticFeedback.lightImpact();
//     } else {
//       setState(() {
//         _traceStatus = TraceStatus.failure; // Immediate failure for wrong start
//         _points = [];
//       });
//       HapticFeedback.heavyImpact();
//       // Reset status after a short delay so the user can try again
//       Future.delayed(const Duration(milliseconds: 500), () {
//         if (_traceStatus == TraceStatus.failure) {
//           setState(() => _traceStatus = TraceStatus.idle);
//         }
//       });
//     }
//   }

//   void _onPanUpdate(DragUpdateDetails details) {
//     if (_traceStatus != TraceStatus.inProgress) return;

//     final size = (context.findRenderObject() as RenderBox).size;

//     // Fail-fast check: If the user draws too far off the general path
//     if (!_isPointOnRoughPath(details.localPosition, size)) {
//       setState(() {
//         _traceStatus = TraceStatus.failure;
//         _points.add(null); // Stop the line
//       });
//       HapticFeedback.heavyImpact();
//       return;
//     }

//     setState(() {
//       _points.add(details.localPosition);
//     });
//   }

//   void _onPanEnd(DragEndDetails details) {
//     if (_traceStatus != TraceStatus.inProgress) {
//       // If we failed during PanStart or PanUpdate, just reset the status
//       Future.delayed(const Duration(milliseconds: 500), () {
//         if (_traceStatus == TraceStatus.failure) {
//           setState(() => _traceStatus = TraceStatus.idle);
//         }
//       });
//       return;
//     }

//     // Add null to stop the line drawing
//     setState(() {
//       _points.add(null);
//     });

//     final size = (context.findRenderObject() as RenderBox).size;

//     if (_checkFinalAccuracy(size)) {
//       setState(() {
//         _traceStatus = TraceStatus.success;
//       });
//       HapticFeedback.vibrate();
//       print("Tracing Success! Moving to next level.");
//       // TODO: Implement navigation to next number/level here.
//     } else {
//       setState(() {
//         _traceStatus = TraceStatus.failure;
//       });
//       HapticFeedback.heavyImpact();
//       print("Tracing failed or incomplete.");

//       // Clear the stroke after a short delay for retry
//       Future.delayed(const Duration(milliseconds: 1000), () {
//         setState(() {
//           _points = [];
//           _traceStatus = TraceStatus.idle;
//         });
//       });
//     }
//   }

//   void _skipOrReset() {
//     setState(() {
//       _points = [];
//       _traceStatus = TraceStatus.idle;
//       // TODO: Logic to load next number goes here.
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final isLandscape = size.width > size.height;

//     return Scaffold(
//       body: Column(
//         children: [
//           // 1. Top Section (Blue Background, Character, and Speech Bubble)
//           Container(
//             height: isLandscape ? size.height * 0.5 : size.height * 0.35,
//             width: double.infinity,
//             decoration: const BoxDecoration(color: Color(0xFF5AB6E0)),
//             child: Stack(
//               alignment: Alignment.center,
//               children: [
//                 Positioned(
//                   bottom: 0,
//                   left: 0,
//                   right: 0,
//                   child: Image.asset(
//                     'assets/blue_background_silhouette.png',
//                     height: 80,
//                     fit: BoxFit.cover,
//                     errorBuilder: (context, error, stackTrace) => Container(
//                       height: 80,
//                       color: Colors.black.withOpacity(0.05),
//                     ),
//                   ),
//                 ),

//                 Positioned(
//                   bottom: 10,
//                   child: SizedBox(
//                     height: isLandscape ? 120 : 150,
//                     child: Image.asset(
//                       'assets/cat_character.png',
//                       errorBuilder: (context, error, stackTrace) => const Icon(
//                         Icons.pets,
//                         size: 150,
//                         color: Colors.orange,
//                       ),
//                     ),
//                   ),
//                 ),

//                 // Speech Bubble
//                 Positioned(
//                   top: MediaQuery.of(context).padding.top + 20,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 25,
//                       vertical: 15,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(30),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 5,
//                         ),
//                       ],
//                     ),
//                     child: const Text(
//                       "Let's write a number!",
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // 2. Bottom Drawing Card (Tracing Area)
//           Expanded(
//             child: Container(
//               color: const Color(0xFFF7F7F7),
//               padding: const EdgeInsets.all(20),
//               child: LayoutBuilder(
//                 builder: (context, constraints) {
//                   return Container(
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFEBEBEB),
//                       borderRadius: BorderRadius.circular(30),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 10,
//                           offset: const Offset(0, 5),
//                         ),
//                       ],
//                     ),
//                     child: GestureDetector(
//                       onPanStart: (details) =>
//                           _onPanStart(details, constraints),
//                       onPanUpdate: _onPanUpdate,
//                       onPanEnd: _onPanEnd,
//                       child: Stack(
//                         children: [
//                           // Custom Painter to draw the number template and user path
//                           CustomPaint(
//                             size: Size.infinite,
//                             painter: TracePainter(
//                               _currentNumber,
//                               _points,
//                               _traceStatus,
//                             ),
//                           ),

//                           // Skip Button
//                           Positioned(
//                             bottom: 15,
//                             right: 25,
//                             child: TextButton(
//                               onPressed: _skipOrReset,
//                               child: Text(
//                                 "Skip",
//                                 style: TextStyle(
//                                   color: Colors.grey.shade600,
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
