import 'package:flutter/material.dart';

class TechLevelPage extends StatefulWidget {
  const TechLevelPage({super.key});

  @override
  State<TechLevelPage> createState() => _TechLevelPageState();
}

class _TechLevelPageState extends State<TechLevelPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<Color?> _backgroundColorAnimation;

  final List<TechSkill> _techSkills = [
    TechSkill(
      title: 'Advanced JavaScript',
      description: 'Developer level, Node.js, and modern frontend',
      date: 'December 15, 2023',
      tag: 'React Specialist',
      tagColor: const Color(0xFF4361EE),
      icon: Icons.code,
    ),
    TechSkill(
      title: 'Cloud Infrastructure & DevOps',
      description: 'AWS Certified',
      date: 'November 22, 2023',
      tag: 'AWS Expert',
      tagColor: const Color(0xFFF9A826),
      icon: Icons.cloud,
    ),
    TechSkill(
      title: 'Data Structures & Algorithms',
      description: 'Core concepts of data organization and efficient',
      date: 'October 01, 2023',
      tag: 'DSA Expert',
      tagColor: const Color(0xFF8B5CF6),
      icon: Icons.analytics,
    ),
    TechSkill(
      title: 'Mobile App Development with Flutter',
      description: 'Flutter Dev',
      date: 'September 10, 2023',
      tag: 'Flutter Dev',
      tagColor: const Color(0xFF3B82F6),
      icon: Icons.phone_android,
    ),
    TechSkill(
      title: 'Machine Learning',
      description: 'Fundamentals supervised and unsupervised',
      date: 'August 20, 2023',
      tag: 'ML Enthusiast',
      tagColor: const Color(0xFFEC4899),
      icon: Icons.psychology,
    ),
    TechSkill(
      title: 'Cybersecurity Essentials',
      description: 'Understanding network security, threat detection, and',
      date: 'July 05, 2023',
      tag: 'Sec Analyst',
      tagColor: const Color(0xFFEF4444),
      icon: Icons.security,
    ),
    TechSkill(
      title: 'Full-Stack Web Development',
      description: 'Full-Stack Dev',
      date: 'June 18, 2023',
      tag: 'Full-Stack Dev',
      tagColor: const Color(0xFF14B8A6),
      icon: Icons.web,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _backgroundColorAnimation = ColorTween(
      begin: const Color(0xFFF8FAFC),
      end: const Color(0xFFF8FAFC),
    ).animate(_animationController);

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar
              SliverAppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                pinned: true,
                title: const Text(
                  'Tech Level Details',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.5,
                  ),
                ),
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 16,
                      color: Color(0xFF475569),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              // Main Content
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Transform.translate(
                        offset: _slideAnimation.value,
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Overall Tech Level Card
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF4361EE),
                                      Color(0xFF3A56D4),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4361EE)
                                          .withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.auto_awesome,
                                        size: 28,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Overall Tech Level',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white70,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Level 2 Active',
                                            style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            height: 4,
                                            width: 100,
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.5),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Progress Overview
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFF1F5F9),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildProgressStat(
                                      title: 'Skills',
                                      value: '7',
                                      icon: Icons.star,
                                      color: const Color(0xFF4361EE),
                                    ),
                                    _buildProgressStat(
                                      title: 'Months',
                                      value: '7',
                                      icon: Icons.calendar_today,
                                      color: const Color(0xFF2ECC71),
                                    ),
                                    _buildProgressStat(
                                      title: 'Level',
                                      value: '2',
                                      icon: Icons.trending_up,
                                      color: const Color(0xFFF9A826),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Tech Skills Header
                              const Padding(
                                padding: EdgeInsets.only(left: 8, bottom: 16),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.architecture,
                                      size: 20,
                                      color: Color(0xFF64748B),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Technical Skills',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Tech Skills List
                              ..._techSkills.asMap().entries.map((entry) {
                                final index = entry.key;
                                final skill = entry.value;

                                return AnimatedContainer(
                                  duration:
                                      Duration(milliseconds: 400 + (index * 100)),
                                  curve: Curves.easeInOut,
                                  transform: Matrix4.translationValues(
                                      0, _slideAnimation.value.dy, 0),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: _buildTechSkillCard(
                                    skill: skill,
                                    index: index,
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressStat({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildTechSkillCard({
    required TechSkill skill,
    required int index,
  }) {
    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Skill Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: skill.tagColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  skill.icon,
                  size: 24,
                  color: skill.tagColor,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Skill Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          skill.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: skill.tagColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: skill.tagColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          skill.tag,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: skill.tagColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    skill.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        skill.date,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2ECC71),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF2ECC71),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TechSkill {
  final String title;
  final String description;
  final String date;
  final String tag;
  final Color tagColor;
  final IconData icon;

  TechSkill({
    required this.title,
    required this.description,
    required this.date,
    required this.tag,
    required this.tagColor,
    required this.icon,
  });
}