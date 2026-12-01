<script setup lang="ts">
interface Task {
  id: number;
  title: string;
  completed: boolean;
}

type Filter = "all" | "active" | "completed";

const title = ref("");
const filter = ref<Filter>("all");
const submitting = ref(false);
const actionError = ref("");

const filters: { label: string; value: Filter }[] = [
  { label: "All", value: "all" },
  { label: "Active", value: "active" },
  { label: "Completed", value: "completed" },
];

const {
  data: tasks,
  pending,
  error,
  refresh,
} = await useFetch<Task[]>("/api/tasks", {
  default: () => [],
});

const total = computed(() => tasks.value.length);

const completed = computed(
  () => tasks.value.filter((task) => task.completed).length,
);

const active = computed(() => total.value - completed.value);

const progress = computed(() =>
  total.value ? Math.round((completed.value / total.value) * 100) : 0,
);

const filteredTasks = computed(() =>
  tasks.value.filter((task) => {
    if (filter.value === "active") return !task.completed;
    if (filter.value === "completed") return task.completed;
    return true;
  }),
);

async function createTask() {
  if (!title.value.trim() || submitting.value) return;

  submitting.value = true;
  actionError.value = "";

  try {
    await $fetch("/api/tasks", {
      method: "POST",
      body: {
        title: title.value.trim(),
        completed: false,
      },
    });

    title.value = "";
    await refresh();
  } catch {
    actionError.value = "Unable to create task.";
  } finally {
    submitting.value = false;
  }
}

async function toggleTask(task: Task) {
  actionError.value = "";

  try {
    await $fetch(`/api/tasks/${task.id}`, {
      method: "PUT",
      body: {
        title: task.title,
        completed: !task.completed,
      },
    });

    await refresh();
  } catch {
    actionError.value = "Unable to update task.";
  }
}

async function deleteTask(id: number) {
  actionError.value = "";

  try {
    await $fetch(`/api/tasks/${id}`, {
      method: "DELETE",
    });

    await refresh();
  } catch {
    actionError.value = "Unable to delete task.";
  }
}
</script>

<template>
  <div class="min-h-screen bg-zinc-950">
    <!-- Header -->
    <header class="border-b border-zinc-800">
      <div
        class="mx-auto flex max-w-4xl items-center justify-between px-6 py-5"
      >
        <div class="flex items-center gap-3">
          <div
            class="flex size-10 items-center justify-center rounded-xl bg-emerald-500 font-bold text-zinc-950"
          >
            CL
          </div>

          <div>
            <h1 class="text-lg font-semibold tracking-tight">CloudLab</h1>
            <p class="text-xs text-zinc-500">Workspace</p>
          </div>
        </div>

        <span class="text-sm text-zinc-400"> Task Manager </span>
      </div>
    </header>

    <main class="mx-auto max-w-4xl space-y-8 px-6 py-10">
      <!-- Introduction -->
      <section>
        <h2 class="text-3xl font-semibold tracking-tight">Overview</h2>
        <p class="mt-2 text-sm text-zinc-400">
          Manage your tasks and track your progress.
        </p>
      </section>

      <!-- Statistics -->
      <section class="grid grid-cols-3 gap-3 sm:gap-4">
        <div class="rounded-xl border border-zinc-800 bg-zinc-900 p-4 sm:p-5">
          <p class="text-xs text-zinc-400 sm:text-sm">Total tasks</p>
          <p class="mt-2 text-3xl font-semibold">
            {{ total }}
          </p>
        </div>

        <div class="rounded-xl border border-zinc-800 bg-zinc-900 p-4 sm:p-5">
          <p class="text-xs text-zinc-400 sm:text-sm">In progress</p>
          <p class="mt-2 text-3xl font-semibold text-amber-400">
            {{ active }}
          </p>
        </div>

        <div class="rounded-xl border border-zinc-800 bg-zinc-900 p-4 sm:p-5">
          <p class="text-xs text-zinc-400 sm:text-sm">Completed</p>
          <p class="mt-2 text-3xl font-semibold text-emerald-400">
            {{ completed }}
          </p>
        </div>
      </section>

      <!-- Progress -->
      <section class="rounded-xl border border-zinc-800 bg-zinc-900 p-5">
        <div class="mb-3 flex items-center justify-between">
          <span class="text-sm font-medium"> Overall progress </span>
          <span class="text-sm font-medium text-emerald-400">
            {{ progress }}%
          </span>
        </div>

        <div class="h-2 overflow-hidden rounded-full bg-zinc-800">
          <div
            class="h-full rounded-full bg-emerald-500 transition-all duration-500"
            :style="{ width: `${progress}%` }"
          />
        </div>
      </section>

      <!-- Add task -->
      <form class="flex gap-3" @submit.prevent="createTask">
        <input
          v-model="title"
          data-cy="task-input"
          maxlength="255"
          placeholder="Add a new task..."
          aria-label="New task title"
          class="min-w-0 flex-1 rounded-xl border border-zinc-800 bg-zinc-900 px-4 py-3 text-sm placeholder:text-zinc-500 outline-none transition focus:border-emerald-500"
        />

        <button
          type="submit"
          data-cy="add-task"
          :disabled="submitting || !title.trim()"
          class="cursor-pointer rounded-xl bg-emerald-500 px-5 py-3 text-sm font-semibold text-zinc-950 transition hover:bg-emerald-400 disabled:cursor-not-allowed disabled:opacity-40"
        >
          {{ submitting ? "Adding..." : "+ Add task" }}
        </button>
      </form>

      <!-- Errors -->
      <div
        v-if="error || actionError"
        role="alert"
        class="rounded-xl border border-red-900/50 bg-red-950/30 p-4 text-sm text-red-400"
      >
        {{ actionError || "Unable to connect to the backend." }}
      </div>

      <!-- Task list -->
      <section class="space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-3">
          <h2 class="text-lg font-semibold">Your tasks</h2>

          <div class="flex rounded-lg border border-zinc-800 bg-zinc-900 p-1">
            <button
              v-for="item in filters"
              :key="item.value"
              :aria-pressed="filter === item.value"
              class="cursor-pointer rounded-md px-3 py-1.5 text-xs font-medium transition"
              :class="
                filter === item.value
                  ? 'bg-zinc-700 text-white'
                  : 'text-zinc-400 hover:text-white'
              "
              @click="filter = item.value"
            >
              {{ item.label }}
            </button>
          </div>
        </div>

        <div v-if="pending" class="py-12 text-center text-zinc-500">
          Loading tasks...
        </div>

        <div
          v-else-if="!filteredTasks.length"
          class="rounded-xl border border-dashed border-zinc-800 py-12 text-center"
        >
          <p class="font-medium text-zinc-300">No tasks found</p>
          <p class="mt-1 text-sm text-zinc-500">
            Add a task or select a different filter.
          </p>
        </div>

        <div v-else class="space-y-2">
          <div
            v-for="task in filteredTasks"
            :key="task.id"
            data-cy="task-row"
            class="group flex items-center gap-4 rounded-xl border border-zinc-800 bg-zinc-900 p-4 transition hover:border-zinc-700"
          >
            <input
              type="checkbox"
              data-cy="task-checkbox"
              :checked="task.completed"
              :aria-label="`Toggle ${task.title}`"
              class="size-5 shrink-0 cursor-pointer accent-emerald-500"
              @change="toggleTask(task)"
            />

            <span
              class="flex-1 break-all text-sm"
              :class="
                task.completed ? 'text-zinc-500 line-through' : 'text-zinc-200'
              "
            >
              {{ task.title }}
            </span>

            <button
              data-cy="delete-task"
              :aria-label="`Delete ${task.title}`"
              class="cursor-pointer rounded-lg px-3 py-2 text-xs text-zinc-500 transition hover:bg-red-500/10 hover:text-red-400"
              @click="deleteTask(task.id)"
            >
              Delete
            </button>
          </div>
        </div>
      </section>

      <footer
        class="border-t border-zinc-800 pt-6 text-center text-xs text-zinc-600"
      >
        CloudLab · Cloud & Platform Engineering
      </footer>
    </main>
  </div>
</template>
