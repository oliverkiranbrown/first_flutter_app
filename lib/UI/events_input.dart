import 'package:first_app/widgets/textFieldInput.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:intl/intl.dart'; // for date formatting
import '../utils/event_image_generator.dart';
import 'dart:ui' as ui;
import 'dart:io';

// a variable to check the state of the event type
enum EventType { hudl, chirp }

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
  EventType _selectedEventType = EventType.hudl;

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

  /// Method to get an event color
  // utility
  Color _getCardColor() {
    switch (_selectedEventType) {
      case EventType.hudl:
        return Colors.blue.shade200;
      case EventType.chirp:
        return Colors.green.shade200;
    }
  }

  IconData _getCardIcon() {
    switch (_selectedEventType) {
      case EventType.hudl:
        return Icons.people;
      case EventType.chirp:
        return Icons.call;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 500,
        height: 500,
        child: Card(
          color: _getCardColor(),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Form(
            key: _eventFormKey,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Create a ${_selectedEventType == EventType.hudl ? 'hudl' : 'chirp'}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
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
                  ToggleButtons(
                    isSelected: [
                      _selectedEventType == EventType.hudl,
                      _selectedEventType == EventType.chirp,
                    ],
                    onPressed: (int index) {
                      setState(() {
                        _selectedEventType = index == 0
                            ? EventType.hudl
                            : EventType.chirp;
                      });
                    },
                    children: const <Widget>[
                      Icon(Icons.people),
                      Icon(Icons.call),
                    ],
                  ),
                  // date picker object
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
                                "New ${_selectedEventType == EventType.hudl ? 'hudl' : 'chirp'}!",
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
                                      backgroundColor: _getCardColor(),
                                      eventIcon: _getCardIcon(),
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
