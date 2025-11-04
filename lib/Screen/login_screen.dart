import 'package:flutter/material.dart';
import '../blocs/login_bloc.dart';
import '../widgets/input_field.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginBloc = LoginBloc();

  @override
  void initState() {
    super.initState();

    _loginBloc.outState.listen((state) {
      switch (state) {
        case LoginState.sucess:
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
          break;
        case LoginState.fail:
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text("Erro"),
              content: Text("Você não possui os privilégios necessários"),
            ),
          );
        case LoginState.idle:
        case LoginState.laoding:
      }
    });
  }

  @override
  void dispose() {
    _loginBloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        backgroundColor: Colors.grey[850],
        body: StreamBuilder<LoginState>(
          stream: _loginBloc.outState,
          initialData: LoginState.laoding,
          builder: (context, asyncSnapshot) {
            switch (asyncSnapshot.data) {
              case LoginState.laoding:
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(Colors.yellowAccent),
                  ),
                );
              case LoginState.sucess:
              case LoginState.fail:
              case LoginState.idle:
              case null:
            }
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(),
                SingleChildScrollView(
                  child: Container(
                    margin: EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Icon(
                          Icons.store_mall_directory,
                          size: 160,
                          color: Colors.green,
                        ),
                        InputField(
                          hint: 'usuário',
                          icon: Icons.person_outline,
                          obscureText: false,
                          stream: _loginBloc.outEmail,
                          onChanged: _loginBloc.changeEmail,
                        ),
                        InputField(
                          hint: "senha",
                          icon: Icons.lock_outline,
                          obscureText: true,
                          stream: _loginBloc.outPassword,
                          onChanged: _loginBloc.changePassword,
                        ),
                        Padding(padding: EdgeInsets.all(16)),
                        StreamBuilder<bool>(
                          stream: _loginBloc.outsubmitValid,
                          builder: (context, asyncSnapshot) {
                            return SizedBox(
                              height: 50,
                              child: TextButton(
                                onPressed: asyncSnapshot.hasData
                                    ? _loginBloc.submit
                                    : null,
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: Text(
                                  "Entrar",
                                  style: TextStyle(fontSize: 20),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
