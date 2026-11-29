package com.makeup;
import static org.junit.jupiter.api.Assertions.assertFalse;
import org.junit.jupiter.api.Test;
class DemoFailureTest {
    @Test
    void panneVolontaire() {
        assertFalse(true, "panne volontaire pour demontrer un pipeline rouge");
    }
}
