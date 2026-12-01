package nl.cloudlab.backend.task;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

class TaskControllerTest {

    private TaskRepository repository;
    private TaskController controller;

    @BeforeEach
    void setUp() {
        repository = mock(TaskRepository.class);
        controller = new TaskController(repository);
    }

    @Test
    void shouldReturnAllTasks() {
        Task task = new Task("Configure Terraform", false);

        when(repository.findAll()).thenReturn(List.of(task));

        List<Task> result = controller.index();

        assertEquals(1, result.size());
        assertEquals("Configure Terraform", result.getFirst().getTitle());
    }

    @Test
    void shouldCreateTask() {
        when(repository.save(any(Task.class)))
            .thenAnswer(invocation -> invocation.getArgument(0));

        Task result = controller.create(
            new TaskRequest("Deploy to Azure", false)
        );

        assertEquals("Deploy to Azure", result.getTitle());
        assertFalse(result.isCompleted());

        verify(repository).save(any(Task.class));
    }

    @Test
    void shouldUpdateTask() {
        Task task = new Task("Configure Terraform", false);

        when(repository.findById(1L)).thenReturn(Optional.of(task));
        when(repository.save(task)).thenReturn(task);

        Task result = controller.update(
            1L,
            new TaskRequest("Terraform configured", true)
        );

        assertEquals("Terraform configured", result.getTitle());
        assertTrue(result.isCompleted());
    }

    @Test
    void shouldDeleteTask() {
        Task task = new Task("Test task", false);

        when(repository.findById(1L)).thenReturn(Optional.of(task));

        controller.delete(1L);

        verify(repository).delete(task);
    }

    @Test
    void shouldReturnNotFoundForMissingTask() {
        when(repository.findById(1L)).thenReturn(Optional.empty());

        ResponseStatusException exception = assertThrows(
            ResponseStatusException.class,
            () -> controller.show(1L)
        );

        assertEquals(HttpStatus.NOT_FOUND, exception.getStatusCode());
    }
}