describe("Task management", () => {
  let title: string;

  beforeEach(() => {
    title = `E2E task ${crypto.randomUUID()}`;
  });

  afterEach(() => {
    cy.request("/api/tasks").then(({ body }) => {
      const task = body.find((task: { title: string }) => task.title === title);

      if (task) {
        return cy.request("DELETE", `/api/tasks/${task.id}`);
      }
    });
  });

  it("should display the application", () => {
    cy.visit("/");

    cy.contains("CloudLab").should("be.visible");
    cy.contains("Overview").should("be.visible");
  });

  it("should create, complete and delete a task", () => {
    cy.intercept("POST", "/api/tasks").as("createTask");
    cy.intercept("PUT", "/api/tasks/*").as("updateTask");
    cy.intercept("DELETE", "/api/tasks/*").as("deleteTask");

    cy.visit("/");

    cy.get('[data-cy="task-input"]').type(title);
    cy.get('[data-cy="add-task"]').click();

    cy.wait("@createTask").its("response.statusCode").should("eq", 201);

    cy.contains('[data-cy="task-row"]', title).should("be.visible");

    cy.contains('[data-cy="task-row"]', title)
      .find('[data-cy="task-checkbox"]')
      .check();

    cy.wait("@updateTask").its("response.statusCode").should("eq", 200);

    cy.contains('[data-cy="task-row"]', title)
      .find('[data-cy="task-checkbox"]')
      .should("be.checked");

    cy.reload();

    cy.contains('[data-cy="task-row"]', title)
      .find('[data-cy="task-checkbox"]')
      .should("be.checked");

    cy.contains('[data-cy="task-row"]', title)
      .find('[data-cy="delete-task"]')
      .click();

    cy.wait("@deleteTask").its("response.statusCode").should("eq", 204);

    cy.contains('[data-cy="task-row"]', title).should("not.exist");
  });

  it("should disable submission of an empty task", () => {
    cy.visit("/");

    cy.get('[data-cy="add-task"]').should("be.disabled");
  });
});
