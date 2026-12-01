package nl.cloudlab.backend;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.postgresql.PostgreSQLContainer;

import nl.cloudlab.backend.task.Task;
import nl.cloudlab.backend.task.TaskRepository;

@Testcontainers
@SpringBootTest
class BackendApplicationTests {

	@Container
	@ServiceConnection
	static PostgreSQLContainer postgres = new PostgreSQLContainer("postgres:19-alpine");

	@Autowired
	private TaskRepository repository;

	@Test
	void contextLoads() {
		assertTrue(postgres.isRunning());
	}

	@Test
	void shouldPersistTask() {
		Task saved = repository.save(
				new Task("Integration test", false));

		assertNotNull(saved.getId());

		Task retrieved = repository.findById(saved.getId())
				.orElseThrow();

		assertEquals("Integration test", retrieved.getTitle());
		assertFalse(retrieved.isCompleted());
	}

	@Test
	void shouldDeletePersistedTask() {
		Task saved = repository.save(
				new Task("Delete integration test", false));

		repository.deleteById(saved.getId());

		assertFalse(repository.existsById(saved.getId()));
	}
}