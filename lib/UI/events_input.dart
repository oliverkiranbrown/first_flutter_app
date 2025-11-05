import 'package:first_app/widgets/textFieldInput.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart'; // for date formatting
import '../utils/event_image_generator.dart';
import 'dart:ui' as ui;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class EventForm extends StatefulWidget {
  const EventForm({super.key});

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final TextEditingController _eventTitleController = TextEditingController();
  final TextEditingController _eventTimeController = TextEditingController();
  final TextEditingController _eventLocationController =
      TextEditingController();
  final GlobalKey _eventGraphicKey = GlobalKey();

  final _eventFormKey = GlobalKey<FormState>();

  /// Method to access keys
  Future<Uint8List?> captureEventGraphic() async {
    try {
      // 1. Access the RenderRepaintBoundary.
      RenderRepaintBoundary boundary =
          _eventGraphicKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      // 2. Convert the Widget to an Image
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      // 3. Convert the image to bytes (png format)
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print("Error capturing image ${e}");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 500,
        height: 400,
        child: Card(
          color: Colors.blue.shade100,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Form(
            key: _eventFormKey,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MyTextField(
                    hint: 'Event Title:',
                    controller: _eventTitleController,
                  ),
                  TextFormField(
                    controller: _eventTimeController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Selected Date & Time',
                      border: const OutlineInputBorder(),
                      labelStyle: Theme.of(
                        context,
                      ).textTheme.bodyMedium, // use theme
                    ),
                  ),
                  MyTextField(
                    hint: 'Event Location:',
                    controller: _eventLocationController,
                  ),
                  TextButton(
                    onPressed: () {
                      DatePicker.showDateTimePicker(
                        context,
                        showTitleActions: true,
                        onConfirm: (date) {
                          String formattedDate = DateFormat(
                            'EEE, MMM d, yyy - h:mm a',
                          ).format(date);
                          setState(() {
                            _eventTimeController.text = formattedDate;
                          });
                        },
                        currentTime: DateTime(2025, 8, 1, 12, 00, 00),
                      );
                    },
                    child: Text('Select Event Start Time'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 2.0,
                      horizontal: 16.0,
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        // function to plot image
                        if (_eventFormKey.currentState!.validate()) {
                          // generate the image here
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                "New Event!",
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  RepaintBoundary(
                                    key: _eventGraphicKey,
                                    child: EventImage(
                                      title: _eventTitleController.text,
                                      location: _eventLocationController.text,
                                      time: _eventTimeController.text,
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                IconButton(
                                  onPressed: () async {
                                    Uint8List? bytes =
                                        await captureEventGraphic();
                                    if (bytes != null) {
                                      final fileLocation = File(
                                        '/Users/oliverbrown/Desktop/Hudl/assets/event_image.png',
                                      );
                                      await fileLocation.writeAsBytes(bytes);
                                      print('Image saved!');
                                    } else {
                                      print('Failed to capture image.');
                                    }
                                  },
                                  icon: Icon(Icons.download),
                                ),
                                IconButton(
                                  onPressed: () => {
                                    // Save image
                                  },
                                  icon: Icon(Icons.share),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      child: Text(
                        'Create Event',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
