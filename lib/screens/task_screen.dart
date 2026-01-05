import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import '../widgets/add_task_dialog.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // รายการการ์ตูนทั้งหมด
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'One Piece',
      description: 'ผจญภัยของลูฟี่และลูกเรือหมวกฟาง',
      priority: Priority.high,
      imageUrl: 'https://m.media-amazon.com/images/S/pv-target-images/1595dc2f5bd3654d3d263b4fce60780b118bb31ee3af7a9dc9c99f89ba415934._SX1080_FMjpg_.jpg',
    ),
    Task(
      id: '2',
      title: 'Naruto',
      description: 'นินจาผมบลอนด์ผู้ใฝ่ฝันเป็นโฮคาเงะ',
      priority: Priority.high,
      imageUrl: 'https://m.media-amazon.com/images/M/MV5BZmQ5NGFiNWEtMmMyMC00MDdiLTg4YjktOGY5Yzc2MDUxMTE1XkEyXkFqcGdeQXVyNTA4NzY1MzY@._V1_.jpg',
    ),
    Task(
      id: '3',
      title: 'Dragon Ball',
      description: 'โงกุนและการผจญภัยตามหาลูกแก้วมังกร',
      priority: Priority.medium,
      imageUrl: 'https://i.ytimg.com/vi/hAt1wqAiUAc/sddefault.jpg',
    ),
    Task(
      id: '4',
      title: 'Attack on Titan',
      description: 'มนุษย์ต่อสู้กับยักษ์ผู้กินคน',
      priority: Priority.medium,
      imageUrl: 'https://static0.dualshockersimages.com/wordpress/wp-content/uploads/2023/02/eren-yeager-attack-on-titan-age-height-and-birthday-of-all-characters.jpg',
    ),
    Task(
      id: '5',
      title: 'Demon Slayer',
      description: 'ทันจิโร่ล่าปีศาจเพื่อรักษาน้องสาว',
      priority: Priority.low,
      imageUrl: 'https://m.media-amazon.com/images/M/MV5BZjZjNzI5MDctY2Y4YS00NmM4LTljMmItZTFkOTExNGI3ODRhXkEyXkFqcGdeQXVyNjc3MjQzNTI@._V1_.jpg',
    ),
  ];

  // เก็บ Task ที่เพิ่งลบไว้สำหรับ Undo
  Task? _lastDeletedTask;
  int? _lastDeletedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Spotify-style header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'การ์ตูนโปรด',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ลากเพื่อจัดอันดับ',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // List
            Expanded(
              child: _tasks.isEmpty
                  ? _buildEmptyState()
                  : _buildTaskList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  // แสดงเมื่อไม่มี Task
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'ยังไม่มีการ์ตูน',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'กดปุ่ม + เพื่อเพิ่มการ์ตูนโปรด',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // สร้าง Task List พร้อม Reorder และ Dismiss
  Widget _buildTaskList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _tasks.length,
      onReorder: _onReorder,
      proxyDecorator: _proxyDecorator,
      itemBuilder: (context, index) {
        final task = _tasks[index];
        
        // ⚠️ Key ต้องอยู่ที่ Dismissible (widget นอกสุด)
        return Dismissible(
          key: ValueKey(task.id),  // ใช้ task.id เป็น Key
          background: _buildDismissBackground(DismissDirection.startToEnd),
          secondaryBackground: _buildDismissBackground(DismissDirection.endToStart),
          confirmDismiss: (direction) => _confirmDelete(task),
          onDismissed: (direction) => _deleteTask(index, task),
          child: TaskTile(
            task: task,
            onToggleComplete: () => _toggleComplete(index),
            onEdit: () => _showEditTaskDialog(index),
            index: index,
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════
  // 📦 REORDER - จัดลำดับ Task ใหม่
  // ═══════════════════════════════════════════════════════
  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      // ⚠️ สำคัญ: ปรับ newIndex เมื่อย้ายลง
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      
      final task = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, task);
    });
  }

  // Decoration ขณะลาก
  Widget _proxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = Curves.easeInOut.transform(animation.value);
        return Transform.scale(
          scale: 1.0 + (scale * 0.05),
          child: Material(
            elevation: 8 * animation.value,
            borderRadius: BorderRadius.circular(12),
            shadowColor: Colors.black26,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // ═══════════════════════════════════════════════════════
  // 🗑️ DELETE - ลบ Task พร้อม Undo
  // ═══════════════════════════════════════════════════════
  Future<bool> _confirmDelete(Task task) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('ต้องการลบ "${task.title}" หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('ลบ'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _deleteTask(int index, Task task) {
    setState(() {
      _lastDeletedTask = task;
      _lastDeletedIndex = index;
      _tasks.removeAt(index);
    });

    // แสดง SnackBar พร้อมปุ่ม Undo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบ "${task.title}" แล้ว'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: _undoDelete,
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _undoDelete() {
    if (_lastDeletedTask != null && _lastDeletedIndex != null) {
      setState(() {
        _tasks.insert(_lastDeletedIndex!, _lastDeletedTask!);
        _lastDeletedTask = null;
        _lastDeletedIndex = null;
      });
    }
  }

  // ═══════════════════════════════════════════════════════
  // ✅ TOGGLE COMPLETE
  // ═══════════════════════════════════════════════════════
  void _toggleComplete(int index) {
    setState(() {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
    });
  }

  // ═══════════════════════════════════════════════════════
  // ➕ ADD TASK
  // ═══════════════════════════════════════════════════════
  void _showAddTaskDialog() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (context) => AddTaskDialog(),
    );
    
    if (task != null) {
      setState(() {
        _tasks.insert(0, task);  // เพิ่มที่ตำแหน่งแรก
      });
    }
  }

  // ═══════════════════════════════════════════════════════
  // ✏️ EDIT TASK
  // ═══════════════════════════════════════════════════════
  void _showEditTaskDialog(int index) async {
    final task = _tasks[index];
    
    final updatedTask = await showDialog<Task>(
      context: context,
      builder: (context) => AddTaskDialog(),
    );
    
    if (updatedTask != null) {
      setState(() {
        _tasks[index] = updatedTask;
      });
    }
  }

  // ═══════════════════════════════════════════════════════
  // 🎨 DISMISS BACKGROUND
  // ═══════════════════════════════════════════════════════
  Widget _buildDismissBackground(DismissDirection direction) {
    final isStartToEnd = direction == DismissDirection.startToEnd;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: isStartToEnd 
          ? Alignment.centerLeft 
          : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(
        Icons.delete_forever,
        color: Colors.white,
        size: 28,
      ),
    );
  }
}