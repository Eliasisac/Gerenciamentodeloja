import 'package:flutter/material.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';

import '../blocs/user_bloc.dart';
import '../widgets/user_tile.dart';

class UserTab extends StatelessWidget {
  const UserTab({super.key});

  @override
  Widget build(BuildContext context) {
    final _userBlock = BlocProvider.of<UserBloc>(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Pesquisar",
              hintStyle: TextStyle(color: Colors.white),
              icon: Icon(Icons.search, color: Colors.white),
              border: InputBorder.none,
            ),
            onChanged: _userBlock.onChangedSearch,
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _userBlock.outUsers,
            builder: (context, asyncSnapshot) {
              if (!asyncSnapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                );
              } else if (asyncSnapshot.data!.length == 0) {
                return Center(
                  child: Text(
                    "Nenhum usuário encontrado",
                    style: TextStyle(color: Colors.white),
                  ),
                );
              } else {
                return ListView.separated(
                  itemBuilder: (context, index) {
                    return UserTile(
                      // Corrigido: Passando o mapa do usuário diretamente
                      user: asyncSnapshot.data![index],
                    );
                  },
                  separatorBuilder: (context, index) =>
                      Divider(color: Colors.white),
                  itemCount: asyncSnapshot.data!.length,
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
