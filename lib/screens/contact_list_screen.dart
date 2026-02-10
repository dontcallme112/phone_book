import 'package:flutter/material.dart';
import 'package:phone_book/screens/contact_screen.dart';
import '../models/contact.dart';
import '../widgets/contact_avatar.dart';
import 'add_edit_contact_screen.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final List<Contact> _contacts = [];
  final TextEditingController _searchController = TextEditingController();
  List<Contact> _filteredContacts = [];

  @override
  void initState() {
    super.initState();
    _filteredContacts = _contacts;
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _contacts;
      } else {
        _filteredContacts = _contacts.where((contact) {
          return contact.fullName.toLowerCase().contains(query) ||
                 contact.phoneNumber.contains(query);
        }).toList();
      }
    });
  }

  void _addOrUpdateContact(Contact? existingContact, Contact newContact) {
    setState(() {
      if (existingContact != null) {
        final index = _contacts.indexOf(existingContact);
        _contacts[index] = newContact;
      } else {
        _contacts.add(newContact);
      }
      _contacts.sort((a, b) => a.fullName.compareTo(b.fullName));
      _filterContacts();
    });
  }

  void _deleteContact(Contact contact) {
    setState(() {
      _contacts.remove(contact);
      _filterContacts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Телефонная книга'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Поиск контактов...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Всего контактов: ${_contacts.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: _filteredContacts.isEmpty
                ? Center(
                    child: Text(
                      _contacts.isEmpty
                          ? 'Нет контактов\nНажмите + чтобы добавить'
                          : 'Контакты не найдены',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = _filteredContacts[index];
                      return Dismissible(
                        key: Key(contact.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Удалить контакт?'),
                              content: Text(
                                  'Вы уверены, что хотите удалить ${contact.fullName}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Отмена'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: TextButton.styleFrom(
                                      foregroundColor: Colors.red),
                                  child: const Text('Удалить'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) {
                          _deleteContact(contact);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${contact.fullName} удален'),
                            ),
                          );
                        },
                        child: ListTile(
                          leading: ContactAvatar(contact: contact),
                          title: Text(contact.fullName),
                          subtitle: Text(contact.phoneNumber),
                          trailing: IconButton(
                            icon: const Icon(Icons.phone),
                            color: Colors.green,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Звонок на ${contact.phoneNumber}...'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContactDetailScreen(
                                  contact: contact,
                                  onUpdate: (updatedContact) {
                                    _addOrUpdateContact(contact, updatedContact);
                                  },
                                  onDelete: () {
                                    _deleteContact(contact);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditContactScreen(
                onSave: (newContact) {
                  _addOrUpdateContact(null, newContact);
                },
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}