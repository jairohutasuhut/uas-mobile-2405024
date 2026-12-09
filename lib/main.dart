
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

const navy = Color(0xFF123B70);
const blue = Color(0xFF2563EB);
const pale = Color(0xFFF2F6FC);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FoodDb.instance.database;
  runApp(const KulinerApp());
}

class KulinerApp extends StatelessWidget {
  const KulinerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Kuliner Riau',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: pale,
      appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
    ),
    home: const LoginPage(),
  );
}

class Food {
  final int? id;
  final String name, category, description, emoji;
  final int price;
  const Food({this.id, required this.name, required this.category, required this.price,
    required this.description, required this.emoji});
  Map<String, Object?> toMap() => {'id': id, 'name': name, 'category': category,
    'price': price, 'description': description, 'emoji': emoji};
  factory Food.fromMap(Map<String, Object?> m) => Food(
    id: m['id'] as int?, name: m['name'] as String, category: m['category'] as String,
    price: m['price'] as int, description: m['description'] as String, emoji: m['emoji'] as String);
}

class FoodDb {
  FoodDb._();
  static final instance = FoodDb._();
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(p.join(dir, 'kuliner_riau.db'), version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE foods(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, category TEXT NOT NULL, price INTEGER NOT NULL, description TEXT NOT NULL, emoji TEXT NOT NULL)');
        final examples = [
          Food(name:'Bolu Kemojo',category:'Kue Tradisional',price:35000,description:'Kue khas Riau dengan aroma pandan dan tekstur lembut. Sering disajikan pada acara keluarga dan perayaan.',emoji:'🍰'),
          Food(name:'Gulai Ikan Patin',category:'Makanan Berat',price:45000,description:'Hidangan ikan patin dengan kuah gulai kaya rempah yang terkenal di Riau.',emoji:'🍲'),
          Food(name:'Asam Pedas Baung',category:'Makanan Berat',price:40000,description:'Olahan ikan dengan kuah asam pedas yang segar dan bercita rasa rempah.',emoji:'🐟'),
          Food(name:'Roti Jala',category:'Camilan',price:20000,description:'Roti berbentuk jaring yang biasa disantap bersama kuah kari.',emoji:'🥞'),
        ];
        for (final f in examples) { await db.insert('foods', f.toMap()); }
      });
    return _db!;
  }
  Future<List<Food>> all() async => (await (await database).query('foods', orderBy:'name'))
      .map(Food.fromMap).toList();
  Future<int> add(Food f) async => (await database).insert('foods', f.toMap());
  Future<int> edit(Food f) async => (await database).update('foods', f.toMap(), where:'id=?', whereArgs:[f.id]);
  Future<int> remove(int id) async => (await database).delete('foods', where:'id=?', whereArgs:[id]);
}

String money(int n) {
  final s = n.toString(); final b = StringBuffer();
  for (var i=0;i<s.length;i++) { b.write(s[i]); if (i<s.length-1 && (s.length-i-1)%3==0) b.write('.'); }
  return 'Rp$b';
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final u=TextEditingController(), pw=TextEditingController();
  bool hide=true;
  @override void dispose(){u.dispose();pw.dispose();super.dispose();}
  void login(){
    if(u.text.trim()=='admin' && pw.text=='123456'){
      Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const MainPage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Login salah. Gunakan admin / 123456.')));
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    body:Container(decoration:const BoxDecoration(gradient:LinearGradient(
      colors:[navy,blue],begin:Alignment.topLeft,end:Alignment.bottomRight)),
      child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),
        child:Card(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),
          child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
            const CircleAvatar(radius:38,backgroundColor:pale,child:Text('🍽️',style:TextStyle(fontSize:38))),
            const SizedBox(height:14),const Text('KULINER RIAU',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:navy)),
            const SizedBox(height:6),const Text('Masuk untuk menjelajahi kuliner tradisional',textAlign:TextAlign.center),
            const SizedBox(height:22),TextField(controller:u,decoration:const InputDecoration(labelText:'Username',prefixIcon:Icon(Icons.person))),
            const SizedBox(height:12),TextField(controller:pw,obscureText:hide,decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock),
              suffixIcon:IconButton(icon:Icon(hide?Icons.visibility:Icons.visibility_off),onPressed:()=>setState(()=>hide=!hide)))),
            const SizedBox(height:20),SizedBox(width:double.infinity,height:48,child:FilledButton(onPressed:login,child:const Text('LOGIN'))),
            const SizedBox(height:12),const Text('Demo login: admin / 123456',style:TextStyle(fontSize:12,color:Colors.black54)),
          ])))))));
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override State<MainPage> createState()=>_MainPageState();
}
class _MainPageState extends State<MainPage>{
  int tab=0;
  @override Widget build(BuildContext context)=>Scaffold(
    body:IndexedStack(index:tab,children:[HomePage(onRefresh:()=>setState((){})),const ProfilePage()]),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
      destinations:const[NavigationDestination(icon:Icon(Icons.home_outlined),label:'Beranda'),
        NavigationDestination(icon:Icon(Icons.person_outline),label:'Profil')]),
  );
}

class HomePage extends StatefulWidget {
  final VoidCallback onRefresh;
  const HomePage({super.key,required this.onRefresh});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage>{
  List<Food> foods=[]; bool busy=true; String search='';
  @override void initState(){super.initState();load();}
  Future<void> load()async{final x=await FoodDb.instance.all();if(mounted)setState((){foods=x;busy=false;});}
  Future<void> form([Food? f])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>FoodFormPage(food:f)));await load();widget.onRefresh();}
  Future<void> del(Food f)async{
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Hapus data?'),
      content:Text('Hapus ${f.name}?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),
      FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus'))]));
    if(ok==true){await FoodDb.instance.remove(f.id!);await load();}
  }
  @override Widget build(BuildContext context){
    final list=foods.where((f)=>f.name.toLowerCase().contains(search.toLowerCase())||f.category.toLowerCase().contains(search.toLowerCase())).toList();
    return Scaffold(appBar:AppBar(title:const Text('Kuliner Tradisional Riau'),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),
      floatingActionButton:FloatingActionButton.extended(onPressed:()=>form(),backgroundColor:blue,foregroundColor:Colors.white,
        icon:const Icon(Icons.add),label:const Text('Tambah Data')),
      body:busy?const Center(child:CircularProgressIndicator()):RefreshIndicator(onRefresh:load,
        child:ListView(padding:const EdgeInsets.fromLTRB(16,16,16,90),children:[
          Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
            gradient:const LinearGradient(colors:[navy,blue])),
            child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('Jelajahi Rasa Melayu',style:TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.bold)),
              SizedBox(height:6),Text('Temukan makanan khas dan cita rasa tradisional Riau.',style:TextStyle(color:Colors.white70))])),
          const SizedBox(height:15),TextField(onChanged:(v)=>setState(()=>search=v),
            decoration:const InputDecoration(hintText:'Cari makanan atau kategori...',prefixIcon:Icon(Icons.search))),
          const SizedBox(height:18),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
            const Text('Daftar Kuliner',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:navy)),
            Text('${list.length} data')]),
          const SizedBox(height:8),
          if(list.isEmpty)const Padding(padding:EdgeInsets.all(25),child:Text('Data tidak ditemukan.'))
          else ...list.map((f)=>Card(margin:const EdgeInsets.only(bottom:9),child:ListTile(
            contentPadding:const EdgeInsets.all(10),leading:CircleAvatar(radius:27,backgroundColor:pale,child:Text(f.emoji,style:const TextStyle(fontSize:26))),
            title:Text(f.name,style:const TextStyle(fontWeight:FontWeight.bold)),
            subtitle:Text('${f.category}\n${money(f.price)}'),isThreeLine:true,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FoodDetailPage(food:f,onEdit:()=>form(f)))),
            trailing:PopupMenuButton<String>(onSelected:(v){if(v=='edit')form(f);if(v=='delete')del(f);},
              itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Hapus'))])))),
        ])));
  }
}

class FoodDetailPage extends StatelessWidget{
  final Food food; final VoidCallback onEdit;
  const FoodDetailPage({super.key,required this.food,required this.onEdit});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Detail Kuliner')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      Container(height:180,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),
        child:Center(child:Text(food.emoji,style:const TextStyle(fontSize:100)))),
      const SizedBox(height:18),Text(food.name,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold,color:navy)),
      const SizedBox(height:8),Chip(label:Text(food.category)),Text(money(food.price),
        style:const TextStyle(fontSize:22,color:blue,fontWeight:FontWeight.bold)),
      const SizedBox(height:20),const Text('Deskripsi',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Text(food.description,style:const TextStyle(fontSize:15,height:1.6)),
      const SizedBox(height:24),FilledButton.icon(onPressed:(){Navigator.pop(context);onEdit();},
        icon:const Icon(Icons.edit),label:const Text('Edit Data')),
    ]));
}

class FoodFormPage extends StatefulWidget{
  final Food? food; const FoodFormPage({super.key,this.food});
  @override State<FoodFormPage> createState()=>_FoodFormPageState();
}
class _FoodFormPageState extends State<FoodFormPage>{
  final keyForm=GlobalKey<FormState>();late TextEditingController n,c,p,d;String emoji='🍽️';
  @override void initState(){super.initState();final f=widget.food;
    n=TextEditingController(text:f?.name??'');c=TextEditingController(text:f?.category??'');
    p=TextEditingController(text:f?.price.toString()??'');d=TextEditingController(text:f?.description??'');emoji=f?.emoji??'🍽️';}
  @override void dispose(){n.dispose();c.dispose();p.dispose();d.dispose();super.dispose();}
  String? requiredValue(String? v)=>(v==null||v.trim().isEmpty)?'Wajib diisi':null;
  Future<void> save()async{
    if(!keyForm.currentState!.validate())return;
    final f=Food(id:widget.food?.id,name:n.text.trim(),category:c.text.trim(),price:int.parse(p.text.trim()),
      description:d.text.trim(),emoji:emoji);
    if(widget.food==null){await FoodDb.instance.add(f);}else{await FoodDb.instance.edit(f);}
    if(!mounted)return;ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:Text(widget.food==null?'Data berhasil ditambahkan':'Data berhasil diperbarui')));
    Navigator.pop(context);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.food==null?'Tambah Data':'Edit Data')),
    body:Form(key:keyForm,child:ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Lengkapi informasi kuliner berikut.'),
      const SizedBox(height:16),TextFormField(controller:n,validator:requiredValue,
        decoration:const InputDecoration(labelText:'Nama makanan',prefixIcon:Icon(Icons.restaurant))),
      const SizedBox(height:12),TextFormField(controller:c,validator:requiredValue,
        decoration:const InputDecoration(labelText:'Kategori',hintText:'Contoh: Makanan Berat')),
      const SizedBox(height:12),TextFormField(controller:p,keyboardType:TextInputType.number,
        validator:(v)=>v==null||int.tryParse(v.trim())==null||int.parse(v.trim())<=0?'Masukkan harga angka yang benar':null,
        decoration:const InputDecoration(labelText:'Harga (angka)',prefixIcon:Icon(Icons.payments))),
      const SizedBox(height:12),TextFormField(controller:d,validator:requiredValue,maxLines:4,
        decoration:const InputDecoration(labelText:'Deskripsi')),
      const SizedBox(height:14),const Text('Pilih ikon makanan',style:TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Wrap(spacing:8,children:['🍽️','🍰','🍲','🐟','🥞','🍜','🍛','🥮'].map((e)=>
        ChoiceChip(label:Text(e,style:const TextStyle(fontSize:22)),selected:emoji==e,onSelected:(_)=>setState(()=>emoji=e))).toList()),
      const SizedBox(height:22),SizedBox(height:48,child:FilledButton.icon(onPressed:save,
        icon:const Icon(Icons.save),label:Text(widget.food==null?'Simpan Data':'Simpan Perubahan'))),
    ])));
}

class ProfilePage extends StatelessWidget{
  const ProfilePage({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Profil Pengguna')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      const SizedBox(height:20),const CircleAvatar(radius:50,backgroundColor:navy,
        child:Icon(Icons.person,size:58,color:Colors.white)),const SizedBox(height:14),
      const Center(child:Text('Administrator',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold,color:navy))),
      const Center(child:Text('admin@kuliner-riau.local',style:TextStyle(color:Colors.black54))),
      const SizedBox(height:25),const Card(child:Column(children:[
        ListTile(leading:Icon(Icons.apps,color:blue),title:Text('Nama Aplikasi'),subtitle:Text('Katalog Kuliner Tradisional Riau')),
        Divider(height:1),ListTile(leading:Icon(Icons.storage,color:blue),title:Text('Penyimpanan Data'),subtitle:Text('SQLite - Database Lokal')),
        Divider(height:1),ListTile(leading:Icon(Icons.school,color:blue),title:Text('Mata Kuliah'),subtitle:Text('Pemrograman Mobile')),
      ])),const SizedBox(height:22),
      OutlinedButton.icon(onPressed:()=>Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder:(_)=>const LoginPage()),(r)=>false),
        icon:const Icon(Icons.logout),label:const Text('Logout'),
        style:OutlinedButton.styleFrom(foregroundColor:Colors.red,padding:const EdgeInsets.all(14))),
      const SizedBox(height:16),const Center(child:Text('Versi 1.0.0',style:TextStyle(color:Colors.black45,fontSize:12))),
    ]));
}
