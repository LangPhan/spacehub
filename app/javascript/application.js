import "@hotwired/turbo-rails";
import * as bootstrap from "bootstrap";
import Chartkick from "chartkick";
import { Chart, registerables } from "chart.js";
import "chartjs-adapter-date-fns";
import React from "react";
import { createRoot } from "react-dom/client";
import SpaceExplorer from "./components/SpaceExplorer";
import BookingCalculator from "./components/BookingCalculator";

Chart.register(...registerables);
Chartkick.use(Chart);
window.Chartkick = Chartkick;
window.bootstrap = bootstrap;
window.dispatchEvent(new Event("chartkick:load"));

const COMPONENTS = {
  SpaceExplorer,
  BookingCalculator
};

const mountedRoots = new WeakMap();

function mountReactIslands() {
  document.querySelectorAll("[data-react-component]").forEach((container) => {
    const componentName = container.dataset.reactComponent;
    const Component = COMPONENTS[componentName];
    if (!Component) return;

    const existingRoot = mountedRoots.get(container);
    if (existingRoot) {
      existingRoot.unmount();
    }

    let props = {};
    if (container.dataset.reactProps) {
      try {
        props = JSON.parse(container.dataset.reactProps);
      } catch (err) {
        console.error(`Failed to parse props for ${componentName}:`, err);
      }
    }

    const root = createRoot(container);
    mountedRoots.set(container, root);
    root.render(React.createElement(Component, props));
  });
}

function unmountReactIslands() {
  document.querySelectorAll("[data-react-component]").forEach((container) => {
    const existingRoot = mountedRoots.get(container);
    if (existingRoot) {
      existingRoot.unmount();
      mountedRoots.delete(container);
    }
  });
}

function bindDemoLoginHelpers() {
  document.querySelectorAll("[data-demo-email]").forEach((button) => {
    if (button.dataset.bound === "true") return;
    button.dataset.bound = "true";

    button.addEventListener("click", () => {
      const emailInput = document.getElementById("user_email");
      const passwordInput = document.getElementById("user_password");
      if (emailInput && passwordInput) {
        emailInput.value = button.dataset.demoEmail || "";
        passwordInput.value = button.dataset.demoPassword || "";
        emailInput.focus();
      }
    });
  });
}

document.addEventListener("turbo:load", () => {
  mountReactIslands();
  bindDemoLoginHelpers();
});

document.addEventListener("turbo:before-cache", () => {
  unmountReactIslands();
});
