<script setup lang="ts">
interface Task {
  id: number;
  title: string;
  completed: boolean;
}

const title = ref("");

const { data: tasks, refresh } = await useFetch<Task[]>("/api/tasks", {
  default: () => [],
});

async function createTask() {
  if (!title.value.trim()) return;

  await $fetch("/api/tasks", {
    method: "POST",
    body: {
      title: title.value,
      completed: false,
    },
  });

  title.value = "";
  await refresh();
}

async function toggleTask(task: Task) {
  await $fetch(`/api/tasks/${task.id}`, {
    method: "PUT",
    body: {
      title: task.title,
      completed: !task.completed,
    },
  });

  await refresh();
}

async function deleteTask(id: number) {
  await $fetch(`/api/tasks/${id}`, {
    method: "DELETE",
  });

  await refresh();
}
</script>

<template>
  <main>
    <h1>CloudLab</h1>
    <p>Task Manager</p>

    <form @submit.prevent="createTask">
      <input v-model="title" placeholder="New task" />
      <button type="submit">Add task</button>
    </form>

    <ul>
      <li v-for="task in tasks" :key="task.id">
        <input
          type="checkbox"
          :checked="task.completed"
          @change="toggleTask(task)"
        />

        <span>{{ task.title }}</span>

        <button @click="deleteTask(task.id)">Delete</button>
      </li>
    </ul>
  </main>
</template>
