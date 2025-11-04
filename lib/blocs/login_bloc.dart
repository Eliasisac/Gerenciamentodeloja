import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc_pattern/flutter_bloc_pattern.dart';
import 'package:gereciamentodeloj/validators/login_validators.dart';
import 'package:rxdart/rxdart.dart';

enum LoginState { idle, laoding, sucess, fail }

class LoginBloc extends BaseBloc with LoginValidators {
  final _emailController = BehaviorSubject<String>();
  final _passwordController = BehaviorSubject<String>();
  final _stateController = BehaviorSubject<LoginState>();

  Stream<String> get outEmail =>
      _emailController.stream.transform(validateEmail);
  Stream<String> get outPassword =>
      _passwordController.stream.transform(validatePassword);
  Stream<bool> get outsubmitValid =>
      Rx.combineLatest2(outEmail, outPassword, (a, b) => true);
  Stream<LoginState> get outState => _stateController.stream;

  Function(String) get changeEmail => _emailController.sink.add;
  Function(String) get changePassword => _passwordController.sink.add;

  StreamSubscription<User?>? _streamSubscription;

  LoginBloc() {
    _streamSubscription = FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) async {
      if (user != null) {
        if (await verifyPrivileges(user)) {
          _stateController.add(LoginState.sucess);
        } else {
          FirebaseAuth.instance.signOut();
          _stateController.add(LoginState.fail);
        }
      } else {
        _stateController.add(LoginState.idle);
      }
    });
  }

  void submit() {
    final email = _emailController.value;
    final password = _passwordController.value;

    _stateController.add(LoginState.laoding);
    FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password)
        .then((value) {})
        .catchError((error) {
          _stateController.add(LoginState.fail);
        });
  }

  Future<bool> verifyPrivileges(User user) async {
    return await FirebaseFirestore.instance
        .collection("admins")
        .doc(user.uid)
        .get()
        .then((doc) {
          if (doc.data() != null) {
            return true;
          } else {
            return false;
          }
        })
        .catchError((error) {
          return false;
        });
  }

  @override
  void dispose() {
    // TODO: implement dispose;
    _emailController.close();
    _passwordController.close();
    _stateController.close();
    _streamSubscription?.cancel();
  }
}
