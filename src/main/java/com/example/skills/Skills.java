package com.example.skills;

import java.util.*;

public class Skills {
    private final Set<String> skills = new LinkedHashSet<>();

    public boolean addSkill(String skill) {
        if (skill == null) return false;
        String trimmed = skill.trim();
        if (trimmed.isEmpty()) return false;
        return skills.add(trimmed);
    }

    public boolean removeSkill(String skill) {
        if (skill == null) return false;
        return skills.remove(skill);
    }

    public boolean hasSkill(String skill) {
        if (skill == null) return false;
        return skills.contains(skill);
    }

    public List<String> getSkills() {
        return Collections.unmodifiableList(new ArrayList<>(skills));
    }

    public int getSkillCount() {
        return skills.size();
    }

    public List<String> findSkillsStartingWith(String prefix) {
        if (prefix == null) throw new IllegalArgumentException("prefix");
        List<String> out = new ArrayList<>();
        for (String s : skills) {
            if (s.startsWith(prefix)) out.add(s);
        }
        return out;
    }
}
