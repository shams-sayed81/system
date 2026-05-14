import 'dart:io';
import 'package:attendants/classes/export.dart';
import 'package:attendants/config/database_config.dart';
import 'package:mysql1/mysql1.dart';

class SqlCenter {
  Future<List> getSessionsnew(var chapter) async {
    var settings = await getsettings();
    var conn = await MySqlConnection.connect(settings);
    var query = 'SELECT * FROM sessions WHERE chpstage = ? && chpname = ? ';
    var result = await conn.query(query, [chapter['stage'], chapter['name']]);
    List sessions = [];
    for (var row in result) {
      sessions.add(row.fields);
    }
    await conn.close();
    return sessions;
  }

  Future<List> getChapters(String stage) async {
    var settings = await getsettings();
    var conn = await MySqlConnection.connect(settings);
    var query = 'SELECT * FROM chapters WHERE stage = ?';
    var result = await conn.query(query, [stage]);
    List chapters = [];
    for (var row in result) {
      chapters.add(row);
    }
    await conn.close();
    return chapters;
  }

  Future downloadAllStudents(List<String> branches) async {
    List<Map<String, dynamic>> students = [];
    var settings = await getsettings();
    var conn = await MySqlConnection.connect(settings);
    String query = "SELECT * FROM students";
    var res = await conn.query(query);
    if (res.isNotEmpty) {
      for (var row in res) {
        students.add(row.fields);
      }
    }
    await conn.close();
    return await Export().exportStudents(students);
  }

  Future submitCodes(List codes, String price) async {
    var conn = await MySqlConnection.connect(await getsettings());
    for (String code in codes) {
      await conn.query("INSERT INTO codes(code,price,bought) VALUES(?,?,?)", [code, price, 'false']);
    }
    await conn.close();
    return "Codes Submitted to site";
  }

  Future<String> check_register(String phone, String parentphone) async {
    var conn = await MySqlConnection.connect(await getsettings());
    String message = "";
    if (parentphone != phone) {
      var results5 = await conn.query("SELECT * FROM students WHERE parentphone=?", [phone]);
      if (results5.isNotEmpty) {
        message = "Phisher :(You Entered The same Phone Number That Another Student Entered It As His Parrent Phone Number)";
      } else {
        message = "Not Phisher";
      }
    } else {
      message = "Phisher :(You Entered The same Phone Number in Parrent Phone and Phone Fields)";
    }
    await conn.close();
    return message;
  }

  Future<String> getNextId(String stage) async {
    var conn = await MySqlConnection.connect(await getsettings());
    var query = "SELECT * FROM students WHERE stage=? && id=(SELECT MAX(id) FROM students WHERE stage=?)";
    String processedStage = stage.replaceAll("Ahmed", " ").replaceAll("QuadroEncoding", " ");
    var results = await conn.query(query, [processedStage, processedStage]);
    String nextId = "1";
    if (results.isNotEmpty) {
      nextId = (results.first.fields['id'] + 1).toString();
    }
    await conn.close();
    return nextId;
  }

  Future<String> register(name, phone, parentphone, stage, branch, state) async {
    var conn = await MySqlConnection.connect(await getsettings());
    var result0 = await conn.query(
      "INSERT INTO students(name,phone,parentphone,stage,center,state) VALUES(?,?,?,?,?,?)",
      [
        name,
        phone.toString().replaceAll(" ", ""),
        parentphone.toString().replaceAll(" ", ""),
        stage,
        branch,
        state
      ],
    );
    await conn.close();
    return result0.insertId.toString();
  }

  Future<List<String>> getBranches() async {
    List<String> branches = [];
    var conn = await MySqlConnection.connect(await getsettings());
    try {
      var results = await conn.query('SELECT name FROM branches ORDER BY id DESC');
      for (var row in results) {
        branches.add(row['name'].toString());
      }
    } catch (e) {
      // Fallback if table doesn't exist
      branches = ["New Damietta", "Sherbin", "Online"];
    }
    await conn.close();
    return branches;
  }

  Future<ConnectionSettings> getsettings() async {
    return ConnectionSettings(
      host: DatabaseConfig.host,
      port: DatabaseConfig.port,
      user: DatabaseConfig.user,
      password: DatabaseConfig.password,
      db: DatabaseConfig.db,
      timeout: const Duration(minutes: 5),
    );
  }

  Future getSessions(mode, stage, branch, name) async {
    var finalresult = {};
    var conn = await MySqlConnection.connect(await getsettings());
    if (mode == "3") {
      var results = await conn.query("SELECT * FROM sessions ORDER BY id ASC", []);
      for (var row in results) {
        finalresult.addAll({row['name'] + row['stage']: row.fields});
      }
    } else if (mode == "900") {
      var results1 = await conn.query("SELECT * FROM attended WHERE stage=? && branch=? && sessionName = ?  ORDER BY id ASC", [stage, branch, name]);
      List attended = [];
      for (var row in results1) {
        attended.add(row.fields['email']);
      }
      finalresult.addAll({"$name$stage": {"attendants": attended.toString()}});
    } else {
      var results2 = await conn.query("SELECT * FROM sessions WHERE stage=? && branch=? ORDER BY id ASC", [stage, branch]);
      for (var row in results2) {
        finalresult.addAll({row['name'] + row['stage']: row.fields});
      }
    }
    await conn.close();
    return finalresult;
  }

  Future getStudent(email) async {
    var conn = await MySqlConnection.connect(await getsettings());
    var results = await conn.query("SELECT * FROM studentsinfo WHERE email=?", [email]);
    await conn.close();
    if (results.isNotEmpty) {
      return results.first;
    } else {
      return "Not Found";
    }
  }

  Future getExpectedStudent(stage0, branch) async {
    var students = {};
    var conn = await MySqlConnection.connect(await getsettings());
    var results = await conn.query("SELECT * FROM students WHERE stage=? AND (center=? OR center=?)", [stage0, branch, "Online"]);
    if (results.isNotEmpty) {
      for (var row in results) {
        students.addAll({row['id']: row.fields});
      }
      await conn.close();
      return students;
    } else {
      await conn.close();
      return "No student found in this stage";
    }
  }

  Future isSessionFound(sessionName, stage0, branch) async {
    String stage1 = stage0.toString().replaceAll(" ", "QuadroEncoding");
    String stage2 = stage0.toString().replaceAll("QuadroEncoding", " ");
    var conn = await MySqlConnection.connect(await getsettings());
    var results = await conn.query("SELECT * FROM sessions WHERE name=? AND (stage=? OR stage = ?) AND branch=?", [sessionName, stage2, stage1, branch]);
    await conn.close();
    if (results.isNotEmpty) {
      return results.first;
    } else {
      return "Not Found";
    }
  }

  Future getStudentsManually(stage0, chpname, sessionname, center) async {
    Map students = {};
    var conn = await MySqlConnection.connect(await getsettings());
    var results = await conn.query("SELECT * FROM students WHERE stage=?", [stage0]);
    if (results.isNotEmpty) {
      Map allStudents = {};
      for (var row in results) {
        allStudents.addAll({row['id']: row.fields});
      }
      students.addAll({"All": allStudents});
    }
    var resultsAttendance = await conn.query("SELECT * FROM attended WHERE chpname=? && chpstage=? && sessionname=?", [chpname, stage0, sessionname]);
    if (resultsAttendance.isNotEmpty) {
      Map attended = {};
      Map marks = {};
      var markResults = await conn.query("SELECT * FROM marks WHERE sessionname=? && chpstage=? && chpname=?", [sessionname, stage0, chpname]);
      if (markResults.isNotEmpty) {
        for (var rowMark in markResults) {
          marks[rowMark['phone']] = rowMark['mark'];
        }
      }
      for (var row2 in resultsAttendance) {
        attended.addAll({row2['phone']: row2.fields..addAll({"mark": marks[row2['phone']] ?? "0"})});
      }
      students.addAll({"Attended": attended});
    }
    await conn.close();
    return students.isEmpty ? "Not Found" : students;
  }

  Future addToAttendants2(List attendants, String sessionName, String chpname, String chpstage, String center) async {
    var conn = await MySqlConnection.connect(await getsettings());
    await conn.query("DELETE FROM attended WHERE sessionname=? && chpname=? && chpstage=? && center=?", [sessionName, chpname, chpstage, center]);
    for (Map student in attendants) {
      try {
        await conn.query("INSERT INTO attended(sessionname,chpname,phone,chpstage,center) VALUES(?,?,?,?,?)", [sessionName, chpname, student['phone'], chpstage, center]);
      } catch (e) {}
    }
    await conn.close();
    return "Success";
  }

  Future addMarks2(String sessionname, String chpname, String chpstage, Map marks) async {
    var conn = await MySqlConnection.connect(await getsettings());
    for (var entry in marks.entries) {
      try {
        var results0 = await conn.query("SELECT * FROM marks WHERE phone=? && sessionname=? && chpstage=? && chpname=? && state=?", [entry.key, sessionname, chpstage, chpname, 'quiz']);
        if (results0.isNotEmpty) {
          await conn.query("UPDATE marks SET mark=? WHERE phone = ? && sessionname=? && chpstage=? && chpname=? && state=?", [entry.value.toString().split("/")[0], entry.key, sessionname, chpstage, chpname, 'quiz']);
        } else {
          await conn.query("INSERT INTO marks(sessionname,phone,chpname,chpstage,mark,state) VALUES(?,?,?,?,?,?)", [sessionname, entry.key, chpname, chpstage, entry.value.toString().split("/")[0], 'quiz']);
        }
      } catch (e) {
        print(e);
      }
    }
    await conn.close();
    return "Success";
  }
}