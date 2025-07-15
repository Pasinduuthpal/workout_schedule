import 'package:hive/hive.dart';
import 'workout_session.dart';

class ExerciseCompletionAdapter extends TypeAdapter<ExerciseCompletion> {
  @override
  final int typeId = 2; // Make sure this doesn't conflict with other type ids

  @override
  ExerciseCompletion read(BinaryReader reader) {
    final exercise = reader.readString();
    final completed = reader.readBool();
    final hasDuration = reader.readBool();
    final duration = hasDuration ? reader.readInt() : null;
    final hasNotes = reader.readBool();
    final notes = hasNotes ? reader.readString() : null;

    return ExerciseCompletion(
      exercise: exercise,
      completed: completed,
      duration: duration,
      notes: notes,
    );
  }

  @override
  void write(BinaryWriter writer, ExerciseCompletion obj) {
    writer.writeString(obj.exercise);
    writer.writeBool(obj.completed);
    writer.writeBool(obj.duration != null);
    if (obj.duration != null) {
      writer.writeInt(obj.duration!);
    }
    writer.writeBool(obj.notes != null);
    if (obj.notes != null) {
      writer.writeString(obj.notes!);
    }
  }
}

class WorkoutSessionAdapter extends TypeAdapter<WorkoutSession> {
  @override
  final int typeId = 3; // Make sure this doesn't conflict with other type ids

  @override
  WorkoutSession read(BinaryReader reader) {
    final id = reader.readString();
    final dayId = reader.readString();
    final date = DateTime.parse(reader.readString());

    final exercisesLength = reader.readInt();
    final exercises = <ExerciseCompletion>[];
    for (var i = 0; i < exercisesLength; i++) {
      exercises.add(ExerciseCompletionAdapter().read(reader));
    }

    final hasStartTime = reader.readBool();
    final startTime = hasStartTime ? DateTime.parse(reader.readString()) : null;

    final hasEndTime = reader.readBool();
    final endTime = hasEndTime ? DateTime.parse(reader.readString()) : null;

    final hasTotalDuration = reader.readBool();
    final totalDuration = hasTotalDuration ? reader.readInt() : null;

    final hasNotes = reader.readBool();
    final notes = hasNotes ? reader.readString() : null;

    final completed = reader.readBool();

    return WorkoutSession(
      id: id,
      dayId: dayId,
      date: date,
      exercises: exercises,
      startTime: startTime,
      endTime: endTime,
      totalDuration: totalDuration,
      notes: notes,
      completed: completed,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutSession obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.dayId);
    writer.writeString(obj.date.toIso8601String());

    writer.writeInt(obj.exercises.length);
    for (var exercise in obj.exercises) {
      ExerciseCompletionAdapter().write(writer, exercise);
    }

    writer.writeBool(obj.startTime != null);
    if (obj.startTime != null) {
      writer.writeString(obj.startTime!.toIso8601String());
    }

    writer.writeBool(obj.endTime != null);
    if (obj.endTime != null) {
      writer.writeString(obj.endTime!.toIso8601String());
    }

    writer.writeBool(obj.totalDuration != null);
    if (obj.totalDuration != null) {
      writer.writeInt(obj.totalDuration!);
    }

    writer.writeBool(obj.notes != null);
    if (obj.notes != null) {
      writer.writeString(obj.notes!);
    }

    writer.writeBool(obj.completed);
  }
}
