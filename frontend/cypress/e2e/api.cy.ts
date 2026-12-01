describe("Task API", () => {
  it("should return tasks", () => {
    cy.request("/api/tasks").then((response) => {
      expect(response.status).to.eq(200);
      expect(response.body).to.be.an("array");
    });
  });

  it("should reject an empty title", () => {
    cy.request({
      method: "POST",
      url: "/api/tasks",
      body: {
        title: "",
        completed: false,
      },
      failOnStatusCode: false,
    })
      .its("status")
      .should("eq", 400);
  });

  it("should reject an oversized title", () => {
    cy.request({
      method: "POST",
      url: "/api/tasks",
      body: {
        title: "a".repeat(256),
        completed: false,
      },
      failOnStatusCode: false,
    })
      .its("status")
      .should("eq", 400);
  });

  it("should return 404 for a missing task", () => {
    cy.request({
      url: "/api/tasks/-1",
      failOnStatusCode: false,
    })
      .its("status")
      .should("eq", 404);
  });
});
