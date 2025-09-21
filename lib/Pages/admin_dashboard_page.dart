import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../constants.dart';
import 'login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  @override
  _AdminDashboardPageState createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<dynamic> users = [];
  List<dynamic> drivers = [];
  List<dynamic> bookings = [];
  int? selectedUserId;

  bool loadingUsers = false;
  bool loadingDrivers = false;
  bool loadingBookings = false;

  final Color themeGreen = const Color(0xFF56FF33);
  final Color themeRed = Colors.redAccent;

  final List<String> userTypes = ['normal', 'admin', 'driver'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchUsers();
    fetchDrivers();
    fetchBookings();
  }

  Future<void> fetchUsers() async {
    setState(() => loadingUsers = true);
    try {
      final response = await http.get(Uri.parse("$BASE_URL/admin/users"));
      if (response.statusCode == 200) {
        setState(() {
          users = jsonDecode(response.body);
          loadingUsers = false;
        });
      } else {
        setState(() => loadingUsers = false);
        Get.snackbar('Error', 'Failed to load users',
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingUsers = false);
      Get.snackbar('Error', 'Network error on users: $e',
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<void> fetchDrivers() async {
    setState(() => loadingDrivers = true);
    try {
      final response = await http.get(Uri.parse("$BASE_URL/admin/drivers"));
      if (response.statusCode == 200) {
        setState(() {
          drivers = jsonDecode(response.body);
          loadingDrivers = false;
        });
      } else {
        setState(() => loadingDrivers = false);
        Get.snackbar('Error', 'Failed to load drivers',
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingDrivers = false);
      Get.snackbar('Error', 'Network error on drivers: $e',
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<void> fetchBookings() async {
    setState(() => loadingBookings = true);
    try {
      final response = await http.get(Uri.parse("$BASE_URL/admin/bookings"));
      if (response.statusCode == 200) {
        setState(() {
          bookings = jsonDecode(response.body);
          loadingBookings = false;
        });
      } else {
        setState(() => loadingBookings = false);
        Get.snackbar('Error', 'Failed to load bookings',
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingBookings = false);
      Get.snackbar('Error', 'Network error on bookings: $e',
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<void> deleteUser(int userId) async {
    final confirmed = await showDeleteConfirmationDialog("User");
    if (!confirmed) return;
    try {
      final response =
          await http.delete(Uri.parse("$BASE_URL/admin/users/$userId"));
      if (response.statusCode == 200) {
        Get.snackbar("Success", "User deleted",
            backgroundColor: themeGreen, colorText: Colors.white);
        await fetchUsers();
      } else {
        Get.snackbar("Error", "Failed to delete user",
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Network error during deletion: $e",
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<void> deleteDriver(int driverId) async {
    final confirmed = await showDeleteConfirmationDialog("Driver");
    if (!confirmed) return;
    try {
      final response =
          await http.delete(Uri.parse("$BASE_URL/admin/drivers/$driverId"));
      if (response.statusCode == 200) {
        Get.snackbar("Success", "Driver deleted",
            backgroundColor: themeGreen, colorText: Colors.white);
        await fetchDrivers();
      } else {
        Get.snackbar("Error", "Failed to delete driver",
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Network error during deletion: $e",
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<void> deleteBooking(int bookingId) async {
    final confirmed = await showDeleteConfirmationDialog("Booking");
    if (!confirmed) return;
    try {
      final response =
          await http.delete(Uri.parse("$BASE_URL/admin/bookings/$bookingId"));
      if (response.statusCode == 200) {
        Get.snackbar("Success", "Booking deleted",
            backgroundColor: themeGreen, colorText: Colors.white);
        await fetchBookings();
      } else {
        Get.snackbar("Error", "Failed to delete booking",
            backgroundColor: themeRed, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Network error during deletion: $e",
          backgroundColor: themeRed, colorText: Colors.white);
    }
    return;
  }

  Future<bool> showDeleteConfirmationDialog(String item) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $item'),
        content: Text('Are you sure you want to delete this $item?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: themeRed),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete')),
        ],
      ),
    ).then((value) => value ?? false);
  }

  Future<void> showUpdateUserDialog(Map user) {
    final usernameController = TextEditingController(text: user['username']);
    final passwordController = TextEditingController();
    String selectedUserType = user['user_type'] ?? 'normal';

    final formKey = GlobalKey<FormState>();
    bool isUpdating = false;

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Update User',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(usernameController, 'Username', true),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password (leave blank to keep unchanged)',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  ),
                  obscureText: true,
                  validator: (val) {
                    if (val != null && val.isNotEmpty && val.length < 6) {
                      return 'Minimum 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedUserType,
                  decoration: const InputDecoration(
                    labelText: 'User Type',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  items: userTypes
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setStateDialog(() => selectedUserType = val);
                    }
                  },
                  validator: (val) => val == null || val.isEmpty
                      ? 'Please select user type'
                      : null,
                ),
              ],
            ),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          actions: [
            TextButton(
              onPressed: isUpdating ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: isUpdating
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setStateDialog(() => isUpdating = true);
                      try {
                        Map<String, dynamic> data = {
                          "username": usernameController.text.trim(),
                          "user_type": selectedUserType,
                        };
                        if (passwordController.text.trim().isNotEmpty) {
                          data["password"] = passwordController.text.trim();
                        }
                        final response = await http.put(
                          Uri.parse('$BASE_URL/admin/users/${user['id']}'),
                          headers: {'Content-Type': 'application/json'},
                          body: json.encode(data),
                        );
                        if (response.statusCode == 200) {
                          Navigator.of(context).pop();
                          await fetchUsers();
                          Get.snackbar(
                            "Success",
                            "User updated",
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );
                        } else {
                          Get.snackbar(
                            "Error",
                            "Failed to update user",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      } catch (e) {
                        Get.snackbar(
                          "Error",
                          "Network error: $e",
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                      setStateDialog(() => isUpdating = false);
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: isUpdating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Update', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _showAddUserDialog() async {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedUserType = userTypes[0];

    final formKey = GlobalKey<FormState>();
    bool isAdding = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Add User',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTextField(usernameController, 'Username', true),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  ),
                  obscureText: true,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Required';
                    if (val.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedUserType,
                  decoration: const InputDecoration(
                    labelText: 'User Type',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  items: userTypes
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setStateDialog(() => selectedUserType = val);
                    }
                  },
                  validator: (val) => val == null || val.isEmpty
                      ? 'Please select user type'
                      : null,
                ),
              ],
            ),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          actions: [
            TextButton(
              onPressed: isAdding ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: isAdding
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setStateDialog(() => isAdding = true);
                      try {
                        final response = await http.post(
                          Uri.parse('$BASE_URL/admin/users'),
                          headers: {'Content-Type': 'application/json'},
                          body: json.encode({
                            'username': usernameController.text.trim(),
                            'password': passwordController.text.trim(),
                            'user_type': selectedUserType,
                          }),
                        );
                        if (response.statusCode == 201) {
                          Navigator.of(context).pop();
                          await fetchUsers();
                          Get.snackbar(
                            "Success",
                            "User added",
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );
                        } else {
                          Get.snackbar(
                            "Error",
                            "Failed to add user",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      } catch (e) {
                        Get.snackbar(
                          "Error",
                          "Network error: $e",
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                      setStateDialog(() => isAdding = false);
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: isAdding
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Add', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      }),
    );
  }

// Helper widget for text fields used above
  Widget _buildTextField1(
      TextEditingController controller, String label, bool required) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      validator: required
          ? (val) => val == null || val.isEmpty ? 'Required' : null
          : null,
    );
  }

// Add this inside your _AdminDashboardPageState class

  Future<void> showUpdateDriverDialog(Map driver) {
    final nameController = TextEditingController(text: driver['name']);
    final phoneController = TextEditingController(text: driver['phone']);
    final taxiNumberController =
        TextEditingController(text: driver['taxi_number']);
    final districtController = TextEditingController(text: driver['district']);
    final passwordController = TextEditingController();
    bool isAvailable = driver['is_available'] == 1;

    final formKey = GlobalKey<FormState>();
    bool isUpdating = false;

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Update Driver',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(nameController, 'Name', true),
                  const SizedBox(height: 16),
                  _buildTextField(phoneController, 'Phone', true,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 16),
                  _buildTextField(taxiNumberController, 'Taxi Number', false),
                  const SizedBox(height: 16),
                  _buildTextField(districtController, 'District', true),
                  const SizedBox(height: 16),
                  SwitchListTile.adaptive(
                    title: const Text('Available'),
                    value: isAvailable,
                    onChanged: (val) => setStateDialog(() => isAvailable = val),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          actions: [
            TextButton(
              onPressed: isUpdating ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
            ),
            ElevatedButton(
              onPressed: isUpdating
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setStateDialog(() => isUpdating = true);
                      try {
                        Map<String, dynamic> data = {
                          "name": nameController.text.trim(),
                          "phone": phoneController.text.trim(),
                          "taxi_number": taxiNumberController.text.trim(),
                          "district": districtController.text.trim(),
                          "is_available": isAvailable ? 1 : 0,
                        };
                        if (passwordController.text.trim().isNotEmpty) {
                          data["password"] = passwordController.text.trim();
                        }
                        final response = await http.put(
                          Uri.parse('$BASE_URL/admin/drivers/${driver['id']}'),
                          headers: {'Content-Type': 'application/json'},
                          body: json.encode(data),
                        );
                        if (response.statusCode == 200) {
                          Navigator.of(context).pop();
                          await fetchDrivers();
                          Get.snackbar(
                            'Success',
                            'Driver updated',
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );
                        } else {
                          Get.snackbar(
                            'Error',
                            'Failed to update driver',
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      } catch (e) {
                        Get.snackbar(
                          'Error',
                          'Network error: $e',
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                      }
                      setStateDialog(() => isUpdating = false);
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(100, 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: isUpdating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Update', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      }),
    );
  }

// Helper widget builder
  Widget _buildTextField(
      TextEditingController controller, String label, bool requiredField,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      keyboardType: keyboardType,
      validator: requiredField
          ? (val) => (val == null || val.isEmpty) ? 'Required' : null
          : null,
    );
  }

  Future<void> _showAddDriverDialog() async {
    await fetchUsers(); // fetch users before showing dialog

    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final taxiNumberController = TextEditingController();
    final districtController = TextEditingController();
    bool isAvailable = true;
    int? selectedUserIdLocal = selectedUserId;

    final formKey = GlobalKey<FormState>();
    bool isAdding = false;

    await showDialog(
        context: context,
        builder: (context) =>
            StatefulBuilder(builder: (context, setStateDialog) {
              return AlertDialog(
                title: const Text('Add Driver',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<int>(
                          decoration: const InputDecoration(
                            labelText: 'Select User',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          value: selectedUserIdLocal,
                          items: users.map<DropdownMenuItem<int>>((u) {
                            return DropdownMenuItem<int>(
                              value: u['id'] as int,
                              child: Text(u['username'] ?? 'Unknown'),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setStateDialog(() => selectedUserIdLocal = val),
                          validator: (val) {
                            if (val == null) return 'Please select a user';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          validator: (val) =>
                              (val == null || val.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (val) =>
                              (val == null || val.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: taxiNumberController,
                          decoration: const InputDecoration(
                            labelText: 'Taxi Number',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: districtController,
                          decoration: const InputDecoration(
                            labelText: 'District',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          validator: (val) =>
                              (val == null || val.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile.adaptive(
                          title: const Text('Available',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          value: isAvailable,
                          onChanged: (val) =>
                              setStateDialog(() => isAvailable = val),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                      onPressed:
                          isAdding ? null : () => Navigator.of(context).pop(),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text('Cancel', style: TextStyle(fontSize: 16)),
                      )),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(100, 40),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: isAdding
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              if (selectedUserIdLocal == null) {
                                Get.snackbar('Error', 'Please select a user',
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white);
                                return;
                              }
                              setStateDialog(() => isAdding = true);
                              try {
                                final body = {
                                  'user_id': selectedUserIdLocal,
                                  'name': nameController.text.trim(),
                                  'phone': phoneController.text.trim(),
                                  'taxi_number':
                                      taxiNumberController.text.trim(),
                                  'district': districtController.text.trim(),
                                  'is_available': isAvailable ? 1 : 0,
                                };
                                final response = await http.post(
                                    Uri.parse('$BASE_URL/admin/drivers'),
                                    headers: {
                                      'Content-Type': 'application/json'
                                    },
                                    body: json.encode(body));
                                if (response.statusCode == 201) {
                                  Navigator.of(context).pop();
                                  fetchDrivers();
                                  Get.snackbar('Success', 'Driver added',
                                      backgroundColor: Colors.green,
                                      colorText: Colors.white);
                                } else {
                                  Get.snackbar('Error', 'Failed to add driver',
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white);
                                }
                              } catch (e) {
                                Get.snackbar('Error', 'Network error: $e',
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white);
                              }
                              setStateDialog(() => isAdding = false);
                            },
                      child: isAdding
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Add', style: TextStyle(fontSize: 16))),
                ],
              );
            }));
  }

  Future<void> _showAddBookingDialog() {
    Get.snackbar("Info", "Add Booking feature coming soon",
        backgroundColor: Colors.blueAccent, colorText: Colors.white);
    return Future.value();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.greenAccent,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: "Users"),
            Tab(icon: Icon(Icons.local_taxi), text: "Drivers"),
            Tab(icon: Icon(Icons.book_online), text: "Bookings"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          loadingUsers
              ? Center(child: CircularProgressIndicator(color: themeGreen))
              : buildUserCards(),
          loadingDrivers
              ? Center(child: CircularProgressIndicator(color: themeGreen))
              : buildDriverCards(),
          loadingBookings
              ? Center(child: CircularProgressIndicator(color: themeGreen))
              : buildBookingCards(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          switch (_tabController.index) {
            case 0:
              _showAddUserDialog();
              break;
            case 1:
              _showAddDriverDialog();
              break;
            case 2:
              _showAddBookingDialog();
              break;
          }
        },
        label: const Text('Add'),
        icon: const Icon(Icons.add),
        backgroundColor: themeGreen,
      ),
    );
  }

  Widget buildUserCards() {
    if (users.isEmpty) {
      return const Center(child: Text("No users found"));
    }
    return RefreshIndicator(
      onRefresh: fetchUsers,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            shadowColor: themeGreen.withOpacity(0.5),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: themeGreen,
                radius: 28,
                child: Text(
                    user['username'] != null && user['username']!.isNotEmpty
                        ? user['username'][0].toString().toUpperCase()
                        : '?',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 24)),
              ),
              title: Text(user['username'] ?? 'Unknown',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text("User Type: ${user['user_type'] ?? 'N/A'}",
                  style: const TextStyle(fontSize: 14)),
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      tooltip: 'Update User',
                      onPressed: () => showUpdateUserDialog(user)),
                  IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      tooltip: 'Delete User',
                      onPressed: () => deleteUser(user['id']))
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildDriverCards() {
    if (drivers.isEmpty) {
      return const Center(child: Text("No drivers found"));
    }
    return RefreshIndicator(
      onRefresh: fetchDrivers,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: drivers.length,
        itemBuilder: (context, index) {
          final driver = drivers[index];
          final available = driver['is_available'] == 1;
          return Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            shadowColor: themeGreen.withOpacity(0.5),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: available ? Colors.green : Colors.redAccent,
                radius: 28,
                child: Icon(available ? Icons.check : Icons.close,
                    color: Colors.white, size: 28),
              ),
              title: Text(driver['name'] ?? 'Unknown',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Phone: ${driver['phone'] ?? 'N/A'}"),
                    Text("Taxi No: ${driver['taxi_number'] ?? 'N/A'}"),
                    Text("District: ${driver['district'] ?? 'N/A'}"),
                  ]),
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      tooltip: 'Update Driver',
                      onPressed: () {
                        showUpdateDriverDialog(driver);
                      }),
                  IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      tooltip: 'Delete Driver',
                      onPressed: () => deleteDriver(driver['id']))
                ],
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }

  Widget buildBookingCards() {
    if (bookings.isEmpty) {
      return const Center(child: Text("No bookings found"));
    }
    return RefreshIndicator(
      onRefresh: fetchBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final b = bookings[index];

          // Safely parse and format the booking time
          DateTime parsedDateTime;
          try {
            parsedDateTime = DateTime.parse(b['booking_time']).toLocal();
          } catch (_) {
            parsedDateTime = DateTime.now();
          }
          final formattedDate =
              DateFormat('yyyy-MM-dd HH:mm').format(parsedDateTime);

          return Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            shadowColor: Theme.of(context).primaryColor.withOpacity(0.3),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).primaryColor,
                radius: 28,
                child: const Icon(Icons.directions_car, color: Colors.white),
              ),
              title: Text("Booking #${b['id']}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text("User: ${b['username'] ?? 'N/A'}"),
                  Text(
                      "Driver: ${b['driver_name'] ?? 'N/A'} (${b['driver_phone'] ?? 'N/A'})"),
                  Text("Taxi Number: ${b['taxi_number'] ?? 'N/A'}"),
                  Text("Pickup: ${b['pickup_location']}"),
                  Text("Destination: ${b['destination']}"),
                  Text("Time: $formattedDate"),
                  Text("Status: ${b['status'] ?? 'N/A'}"),
                ],
              ),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueAccent),
                    tooltip: 'Edit Booking',
                    onPressed: () {
                      Get.snackbar("Info", "Booking edit feature coming soon",
                          backgroundColor: Colors.blueAccent,
                          colorText: Colors.white);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    tooltip: 'Delete Booking',
                    onPressed: () => deleteBooking(b['id']),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
