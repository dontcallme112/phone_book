import 'package:flutter/material.dart';
import 'dart:io';
import '../models/contact.dart';
import '../widgets/contact_avatar.dart';
import 'add_edit_contact_screen.dart';

class ContactDetailScreen extends StatefulWidget {
  final Contact contact;
  final Function(Contact) onUpdate;
  final VoidCallback onDelete;

  const ContactDetailScreen({
    super.key,
    required this.contact,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  late Contact _contact;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
  }

  Future<void> _editContact() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditContactScreen(
          contact: _contact,
          onSave: (updatedContact) {
            setState(() {
              _contact = updatedContact;
            });
            widget.onUpdate(updatedContact);
          },
        ),
      ),
    );
  }

  Future<void> _deleteContact() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить контакт?'),
        content: Text('Вы уверены, что хотите удалить ${_contact.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_contact.fullName} удален')),
      );
    }
  }

  void _callContact() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Звонок на ${_contact.phoneNumber}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _sendSMS() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Отправка SMS...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Информация о контакте'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editContact,
            tooltip: 'Редактировать',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteContact,
            tooltip: 'Удалить',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.inversePrimary,
              ),
              child: Column(
                children: [
                  _contact.photoPath != null && _contact.photoPath!.isNotEmpty
                      ? CircleAvatar(
                          radius: 80,
                          backgroundImage: FileImage(File(_contact.photoPath!)),
                        )
                      : ContactAvatar(contact: _contact, radius: 80),
                  const SizedBox(height: 16),
                  Text(
                    _contact.fullName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.phone,
                    label: 'Телефон',
                    value: _contact.phoneNumber,
                  ),
                  if (_contact.email != null && _contact.email!.isNotEmpty)
                    _buildInfoCard(
                      icon: Icons.email,
                      label: 'Email',
                      value: _contact.email!,
                    ),
                  if (_contact.notes != null && _contact.notes!.isNotEmpty)
                    _buildInfoCard(
                      icon: Icons.note,
                      label: 'Заметки',
                      value: _contact.notes!,
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _callContact,
                          icon: const Icon(Icons.phone),
                          label: const Text('Позвонить'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _sendSMS,
                          icon: const Icon(Icons.message),
                          label: const Text('SMS'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 28,
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}