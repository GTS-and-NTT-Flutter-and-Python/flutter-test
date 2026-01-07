import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kmml/core/routes/app_routes.dart';


class Addproductpage extends StatefulWidget {
  const Addproductpage({super.key});

  @override
  State<Addproductpage> createState() => _AddproductpageState();
}

class _AddproductpageState extends State<Addproductpage> {
  String? selectedValue;
  String? selectAge;
  List<File> _images = [];
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final FlutterSecureStorage storage = FlutterSecureStorage();

  Future<void> addProduct() async {

    if(isLoading) return;

    setState(() {
      isLoading = true;
    });

    try{

      final url = Uri.parse("https://book.kyawmgmglwin.site:5000/api/v1/books");
      String? token = await storage.read(key: 'access_token');
      print("token $token");

      if(token == null) {
        showToast("Unauthorized", success: false);
        print("Token not found");
        return;
      }

      var request = http.MultipartRequest("POST", url);

      request.headers.addAll({
        "Authorization": "Bearer $token",
      });

      request.fields["title"] = titleController.text;
      request.fields["price"] = priceController.text;
      request.fields["stock"] = priceController.text;
      request.fields["remark"] = remarkController.text;
      request.fields["type"] = selectedValue ?? "";
      request.fields["age"] = selectAge ?? "";

      for(var image in _images) {
        request.files.add(
          await http.MultipartFile.fromPath("images", image.path),
        );
      }

      var streamResponse = await request.send();
      var response = await http.Response.fromStream(streamResponse);

      final res = jsonDecode(response.body);

      if (res['code'] == 200) {
        setState(() {
          resetForm();
          isLoading = false;
        });
        showToast("Book add successfully", success: true);
        print("Add Success $res");
      } else {
        setState(() {
          isLoading = false;
        });
        showToast("Error", success: false);
        print("Add Failed $res");
      }

    }catch(e) {
      setState(() {
        isLoading = false;
      });
      showToast("Server error", success: false);
      print("Erro product add");
    }
  }

  void resetForm() {
    titleController.clear();
    priceController.clear();
    stockController.clear();
    remarkController.clear();

    setState(() {
      selectedValue = null;
      selectAge = null;
      _images.clear();
    });
  }

  void showToast(String message, {bool success = true}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2, // important for iOS / Web
      backgroundColor: success ? Colors.green : Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<void> pickImageFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _images.add(File(pickedFile.path));
      });
    }
  }

  Future<void> pickImageFromGallery() async {
    final List<XFile>? pickFiles = await _picker.pickMultiImage();

    if (pickFiles != null) {
      setState(() {
        _images = pickFiles.map((e) => File(e.path)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true ,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text("Add Product", style: TextStyle(
        color: Colors.white
      ),),),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child:  Column(
            children: [
              SizedBox(height: 40,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [SizedBox(
                  width: 350,
                  child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(12),

                      ),
                      child: Padding(
                        padding: EdgeInsets.only(left: 16, top: 30, right: 16, bottom: 30),
                        child: SingleChildScrollView(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: titleController,
                                        validator: (value) {
                                          if(value == null || value.isEmpty){
                                            return "Product Name မဖြည့်ရသေးပါ";
                                          }
                                          return null;
                                        },
                                        style: TextStyle(
                                          color: Colors.black,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: "Product Name",
                                          labelStyle: TextStyle(
                                            color: Colors.black,
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              borderSide: BorderSide(color: Colors.black, width: 2)
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              borderSide: BorderSide(color: Colors.blue, width: 2)
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10,),
                                    Expanded(
                                      child: TextFormField(
                                        controller: priceController,
                                        validator: (value) {
                                          if(value == null || value.isEmpty) {
                                            return "Price မဖြည့်ရသေးပါ";
                                          }
                                          return null;
                                        },
                                        style: TextStyle(
                                            color: Colors.black
                                        ),
                                        decoration: InputDecoration(
                                            labelText: "Price",
                                            labelStyle: TextStyle(
                                                color: Colors.black
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.black, width: 2)
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.blue, width: 2)
                                            )
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30,),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: stockController,
                                        validator: (value) {
                                          if(value == null || value.isEmpty) {
                                            return "Stock မဖြည့်ရသေးပါ";
                                          }
                                          return null;
                                        },
                                        style: TextStyle(
                                            color: Colors.black
                                        ),
                                        decoration: InputDecoration(
                                            labelText: "Stock",
                                            labelStyle: TextStyle(
                                                color: Colors.black
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: Colors.black, width: 2),
                                                borderRadius: BorderRadius.circular(12)
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.blue, width: 2)
                                            )
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 10,),
                                    Expanded(
                                      child: TextFormField(
                                        controller: remarkController,
                                        style: TextStyle(
                                            color: Colors.black
                                        ),
                                        decoration: InputDecoration(
                                            labelText: "Remark",
                                            labelStyle: TextStyle(
                                                color: Colors.black
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.black, width: 2)
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.blue, width: 2)
                                            )
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 30,),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                          validator: (value) {
                                            if(value == null || value.isEmpty) {
                                              return "Type မရွေးရသေးပါ";
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                              enabledBorder: OutlineInputBorder(
                                                  borderSide: BorderSide(color: Colors.black, width: 2 ),
                                                  borderRadius: BorderRadius.circular(12)
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                  borderSide: BorderSide(color: Colors.blue, width: 2)
                                              ),
                                              labelText: "Choice Type",
                                              labelStyle: TextStyle(color: Colors.black)
                                          ),
                                          items: ["Story", "Education", "Novel"]
                                              .map((e) => DropdownMenuItem(child: Text(e), value: e,)).toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              selectedValue = value;
                                            });
                                          }),
                                    ),
                                    SizedBox(width: 30,),

                                    Expanded(
                                      child: DropdownButtonFormField(
                                          validator: (value) {
                                            if(value == null || value.isEmpty) {
                                              return "Age မရွေးရသေးပါ";
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                              labelText: "Choice Age",
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: BorderSide(color: Colors.black, width: 2),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                  borderSide: BorderSide(color: Colors.blue, width: 2)
                                              )
                                          ),
                                          items: ["0.3 year", "4-7 year", "8-12 year"]
                                              .map((e) => DropdownMenuItem(child: Text(e), value: e,)).toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              selectAge = value;
                                            });
                                          }),
                                    ),
                                  ],
                                ),


                                SizedBox(height: 40,),
                                DottedBorder(
                                  padding: EdgeInsets.only(left: 4, top: 8, right: 4, bottom: 6),
                                  color: Colors.lightBlueAccent,
                                  strokeWidth: 1,
                                  dashPattern: [6, 3],
                                  borderType: BorderType.RRect,
                                  radius: Radius.circular(12),
                                  child: Column(
                                    children: [
                                      _images.length == 0
                                          ? Text("Choice image",
                                        style: TextStyle(
                                            color: Colors.blue,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20
                                        ),)
                                          :GridView.builder(
                                          shrinkWrap: true,
                                          physics: NeverScrollableScrollPhysics(),
                                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 3,
                                              crossAxisSpacing: 5,
                                              mainAxisSpacing: 5
                                          ),
                                          itemCount: _images.length,
                                          itemBuilder: (context, index){
                                            return Stack(
                                                children: [
                                                  ClipRRect(
                                                    borderRadius : BorderRadius.circular(8),
                                                    child: Image.file(
                                                      _images[index],
                                                      fit: BoxFit.cover,
                                                      width: double.infinity,
                                                      height: double.infinity,
                                                    ) ,
                                                  ),
                                                  Positioned(
                                                    top: 4,
                                                    right: 4,
                                                    child:  GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          _images.removeAt(index);
                                                        });
                                                      },
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          color: Colors.red,
                                                          shape: BoxShape.circle
                                                        ),
                                                        padding: EdgeInsets.all(4),
                                                        child: Icon(Icons.close, size: 16),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                            );
                                          }),
                                      SizedBox(
                                        height: 30,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          IconButton(onPressed: () {
                                            pickImageFromCamera();
                                          }, icon: Icon(Icons.camera_alt, size: 30, color: Colors.blue,)),
                                          IconButton(onPressed: () {
                                            pickImageFromGallery();
                                          }, icon: Icon(Icons.image, size: 30, color: Colors.blue,))
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                SizedBox(height: 50,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    ElevatedButton(onPressed: isLoading ? null :() {
                                      if(_formKey.currentState!.validate()){
                                        addProduct();
                                      };
                                    },
                                        child: isLoading
                                        ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 3,
                                            color: Colors.blue,
                                          ),
                                        )
                                        : Text("Upload",
                                          style: TextStyle(
                                              color: Colors.blue
                                          ),)
                                    ),
                                    ElevatedButton(onPressed: () {
                                      Navigator.pushReplacementNamed(context,
                                        AppRoutes.home
                                      );
                                    },
                                        child: Text("Cancel",
                                            style: TextStyle(
                                                color: Colors.blue
                                            )))
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      )
                  ),
                ),
                ],
              ),
            ],
          ),
        )
    );
  }
}
