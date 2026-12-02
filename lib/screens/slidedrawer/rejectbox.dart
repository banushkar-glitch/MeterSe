import 'package:flutter/material.dart';
import '../../utils/app_text.dart';

void showCancellationWarningPopup(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,

    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        contentPadding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          10,
        ),

        content: Text(
          AppText.getText("Frequent ride cancellations may lead to a temporary account block.\n\nAfter 2 cancellations, your account may be blocked for 12 hours.\n\nUnblocking charges may apply."),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black,
          ),
        ),

        actionsPadding: EdgeInsets.zero,

        actions: [

          Row(
            children: [

              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 50,
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey),
                        right: BorderSide(color: Colors.grey),
                      ),
                    ),
                    child: Text(
                      AppText.getText("Cancel"),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 50,
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey),
                      ),
                    ),
                    child: Text(
                      AppText.getText("OK"),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}