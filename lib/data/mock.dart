import 'package:flutter/foundation.dart';

class Session {
  static final name = ValueNotifier<String>('Shoaib');
  static final email = ValueNotifier<String>('shoaib@postermate.app');
}

/// thumb: 0 = blue blob, 1 = "B", 2 = "Lace", 3 = "Rt"
class TemplateItem {
  final String title;
  final int thumb;
  final bool free;
  final List<String> tags;
  const TemplateItem(this.title, this.thumb, this.free, this.tags);
}

const categories = ['All', 'Logo', 'Poster', 'Social Media', 'Business Card'];

const templates = [
  TemplateItem('Minimalist Poster', 0, false, ['Poster']),
  TemplateItem('Retro Logo', 1, true, ['Poster', 'Logo']),
  TemplateItem('Retro Logo', 2, true, ['Poster', 'Logo']),
  TemplateItem('Modern Logo', 3, true, ['Poster', 'Logo']),
  TemplateItem('Retro Logo', 2, true, ['Poster', 'Logo']),
  TemplateItem('Minimalist Poster', 0, true, ['Poster']),
  TemplateItem('Story Pack', 1, true, ['Social Media']),
  TemplateItem('Studio Card', 3, true, ['Business Card']),
];

class Project {
  String title;
  final int thumb;
  String updated;
  Project(this.title, this.thumb, this.updated);
}

List<Project> seedProjects() => [
      Project('Conference Banner v2', 0, 'Updated 2 days ago'),
      Project('Brand Logo Draft', 1, 'Updated 2 days ago'),
      Project('Lace Cafe Menu', 2, 'Updated 3 days ago'),
      Project('Retro Tour Poster', 3, 'Updated 5 days ago'),
      Project('Launch Banner', 0, 'Updated 1 week ago'),
    ];
