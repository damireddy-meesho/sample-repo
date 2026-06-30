package com.example.skills;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

public class SkillsTest {
    private Skills skills;

    @BeforeEach
    void setUp() {
        skills = new Skills();
    }

    @Test
    void addAndHasSkill() {
        assertTrue(skills.addSkill("Java"));
        assertTrue(skills.hasSkill("Java"));
        assertFalse(skills.addSkill("Java")); // duplicate
        assertEquals(1, skills.getSkillCount());
        List<String> list = skills.getSkills();
        assertEquals(List.of("Java"), list);
    }

    @Test
    void invalidAdds() {
        assertFalse(skills.addSkill(null));
        assertFalse(skills.addSkill("   "));
        assertEquals(0, skills.getSkillCount());
    }

    @Test
    void removeSkillScenarios() {
        skills.addSkill("Python");
        assertTrue(skills.removeSkill("Python"));
        assertFalse(skills.removeSkill("Python"));
        assertFalse(skills.removeSkill(null));
    }

    @Test
    void findStartingWithAndErrors() {
        skills.addSkill("Java");
        skills.addSkill("JavaScript");
        skills.addSkill("C");
        List<String> found = skills.findSkillsStartingWith("Java");
        assertEquals(2, found.size());
        assertThrows(IllegalArgumentException.class, () -> skills.findSkillsStartingWith(null));
    }
}
