import 'package:flutter/material.dart';
import '../models/person.dart';
import '../services/api_service.dart';
import 'add_person_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Person>> persons;

  @override
  void initState() {
    super.initState();
    persons = ApiService.getPersons();
  }

  void refresh() {
    setState(() {
      persons = ApiService.getPersons();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Contacts")),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddPersonScreen()),
          );
          refresh();
        },
      ),
      body: FutureBuilder<List<Person>>(
        future: persons,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Aucun contact"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, i) {
              final p = snapshot.data![i];
              return Dismissible(
                key: Key(p.id.toString()),
                onDismissed: (_) async {
                  await ApiService.deletePerson(p.id!);
                  refresh();
                },
                child: ListTile(
                  title: Text("${p.nom} ${p.prenom}"),
                  subtitle: Text(p.telephone),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
