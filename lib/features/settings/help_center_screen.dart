import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          ExpansionTile(
            title: const Text('How do I track my order?', style: TextStyle(fontWeight: FontWeight.bold)),
            children: const [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('You can track your order in the "Track Order" screen after placing it, or go to Profile > My Orders.'),
              )
            ],
          ),
          ExpansionTile(
            title: const Text('What payment methods are accepted?', style: TextStyle(fontWeight: FontWeight.bold)),
            children: const [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('We currently accept Visa, Mastercard, and ACLEDA QR codes.'),
              )
            ],
          ),
          const Divider(height: 32),
          Text('Contact Us', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: AppConstants.spacingM),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email Support'),
            subtitle: const Text('support@fooddelivery.com'),
            onTap: (){},
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Call Us'),
            subtitle: const Text('+855 12 345 678'),
            onTap: (){},
          )
        ],
      ),
    );
  }
}
