import 'package:carteira_design_system/carteira_design_system.dart';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/session_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({required this.session,super.key});
  final SessionController session;
  @override
  State<LoginView> createState()=>_LoginViewState();
}
class _LoginViewState extends State<LoginView> {
  final _name=TextEditingController();
  final _email=TextEditingController(text:'demo@motocare.app');
  final _password=TextEditingController(text:'123456');
  bool _register=false;
  @override
  void initState(){super.initState();widget.session.addListener(_changed);}
  void _changed(){if(mounted)setState((){});}
  @override
  void dispose(){widget.session.removeListener(_changed);_name.dispose();_email.dispose();_password.dispose();super.dispose();}
  Future<void> _submit() async {
    if (_register && _name.text.trim().length<2){_show('Informe seu nome.');return;}
    if(!_email.text.contains('@')){_show('Informe um e-mail válido.');return;}
    if(_password.text.length<6){_show('A senha precisa de pelo menos 6 caracteres.');return;}
    await widget.session.login(emailValue:_email.text,password:_password.text,
      registrationName:_register?_name.text:null);
  }
  void _show(String message){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));}
  @override
  Widget build(BuildContext context) {
    final session=widget.session;
    return AppScaffold(
      showAppBar:false,
      body:Center(child:SingleChildScrollView(child:ConstrainedBox(
        constraints:const BoxConstraints(maxWidth:450),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          const Gap.xxl(),
          Center(child:Container(width:88,height:88,decoration:BoxDecoration(
            color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(24)),
            child:Icon(Icons.two_wheeler,size:50,color:Theme.of(context).colorScheme.primary))),
          const Gap.xl(),
          Text('MotoCare',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight:FontWeight.w800)),
          const Gap.sm(),
          Text('Sua moto sempre em dia.',textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodyLarge),
          const Gap.xxl(),
          if(_register)...[AppTextField(label:'Nome completo',controller:_name,prefixIcon:Icons.person_outline),const Gap.md()],
          AppTextField(key:const Key('email'),label:'E-mail',controller:_email,
            prefixIcon:Icons.mail_outline,keyboardType:TextInputType.emailAddress),
          const Gap.md(),
          PasswordField(key:const Key('password'),controller:_password,label:'Senha',showStrength:_register),
          if(session.error!=null)...[
            const Gap.md(),
            Text(session.error!,textAlign:TextAlign.center,style:TextStyle(color:Theme.of(context).colorScheme.error)),
          ],
          const Gap.xl(),
          AppButton(key:const Key('login_submit'),label:_register?'Criar conta':'Entrar',
            isLoading:session.busy,onPressed:session.busy?null:_submit,icon:Icons.arrow_forward),
          const Gap.sm(),
          AppButton.text(label:_register?'Já tenho conta':'Criar minha conta',
            onPressed:session.busy?null:(){setState((){_register=!_register;session.error=null;});}),
          const Gap.xl(),
          Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
            const Row(children:[Icon(Icons.info_outline,size:20),SizedBox(width:8),Text('Acesso de demonstração')]),
            const Gap.sm(),
            const SelectableText('demo@motocare.app   •   senha 123456'),
            const Gap.sm(),
            Text('API: ${ApiClient.baseUrl}',style:Theme.of(context).textTheme.bodySmall,textAlign:TextAlign.center),
          ]))),
          const Gap.xxl(),
        ]),
      ))),
    );
  }
}
