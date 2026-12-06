# Lightning Web Components Standard

For components, templates, JavaScript, CSS, wire adapters, client interactions and component metadata. Read with `docs/standards/security.md` and `docs/standards/testing.md`. Add `docs/standards/apex.md` when a component calls Apex, and `docs/standards/flow.md` for Flow screen components.

## Before building

- Read the component's metadata and sfdx-project.json, and keep existing API versions. Check that each base component, module and target is supported where the component will run; a feature available in one container may not work in another.
- Inspect existing components, shared utilities, styling and Apex services. Do not assume Jest, linting, formatting or TypeScript are installed.
- Build the smallest structure that meets the requirement. No state-management library or component framework without agreement. Do not invent screens or workflows beyond the supplied design.

## Design and contracts

- Give each component one coherent responsibility. Split for reuse, complexity or independent behaviour, not for every visual fragment.
- Public properties belong to the parent. Never mutate them, or wire results. Copy data before editing it locally.
- Use getters for derived display state, with no side effects.
- Communicate between parent and child with properties and events. Use Lightning Message Service only across genuinely separate component boundaries, and never a global event bus.

## Data access

- Prefer Lightning Data Service, record form components and the UI API. Use Apex only for logic or data they cannot provide; apex.md and security.md then apply to that Apex.
- Use schema imports for objects and fields. No hard-coded record IDs, URLs or assumptions about labels.
- Use `@wire` for reactive reads and imperative calls for mutations or when timing must be controlled. Wired Apex must be cacheable and read-only.
- Request only the fields and records needed, paginate large sets, and debounce queries driven by typing.
- Client validation is for usability. The server validates again.
- Handle records that were deleted, became inaccessible or changed since the component loaded.

## State, saving and refresh

- Model the states the interface needs: loading, empty, loaded, refreshing, saving, success and error. An empty result is not an error, and an error must never appear as an empty list.
- Wrap imperative calls in `try`/`catch`/`finally` so pending state resets on success and on failure.
- Guard against duplicate submissions where they would cause harm, and keep the server consistent regardless.
- Ignore stale responses, so an older reply never overwrites newer user input.
- After a change, refresh the real data source: `refreshApex` with the stored wire result for wired Apex, `notifyRecordUpdateAvailable` for records changed outside Lightning Data Service, and `RefreshView` only where the container supports it. Never reload the page to refresh one component.
- Optimistic updates need a rollback path. They are not a default.

## Templates and styling

- Use base components for inputs, buttons, forms and tables. Use `lwc:if`, `lwc:elseif` and `lwc:else` in new code.
- Key iterations with stable record IDs, never array positions.
- Keep heavy transformation out of rendering. Templates support only the syntax the API version allows, not arbitrary expressions.
- Use SLDS classes and styling hooks. Never reach into a base component's shadow DOM or rely on its internal CSS classes.
- Format dates, numbers and currency with base formatted components or `Intl`. Keep date-only and date-time values distinct to avoid time-zone shifts.
- Use custom labels where localisation or reuse warrants them.
- Make layouts responsive for the real targets. A desktop test does not prove mobile support.

## Accessibility

- Every control has an accessible name and a visible label. Use semantic HTML and base controls, never clickable `div` elements.
- Everything works from the keyboard, with visible focus and a logical tab order. Nothing relies on hover alone.
- Informative images have alternative text; decorative content is hidden from assistive technology.
- Validation messages are tied to their inputs, and important status changes are announced without excess.
- Never show state through colour alone. Keep contrast, zoom and reflow working.
- Modals set initial focus, contain focus and return it on close. Move focus deliberately after navigation or failed validation, and never steal it during a background refresh.
- Loading indicators have accessible text, empty states explain themselves, and errors are actionable, safe and allow a retry.

## Events, lifecycle and navigation

- Name custom events descriptively and keep payloads minimal. Events do not bubble and are not composed unless the contract needs wider reach. Pass primitives or copies, never internal objects.
- Navigate with `NavigationMixin`; never build internal Salesforce URLs. Use notification APIs the container supports.
- `connectedCallback` can run more than once, so guard one-time setup. Use `renderedCallback` only when the DOM is needed, guard it, and avoid state changes that re-render in a loop.
- Use `this.template.querySelector` or refs, never document-wide queries. Remove listeners, subscriptions, observers and timers in `disconnectedCallback`.

## Security and third-party code

- Treat URL parameters, browser state, external content and event payloads crossing a trust boundary as untrusted.
- Never put credentials, tokens, sensitive records or stack traces in console output, browser storage, URLs or displayed errors.
- Never insert untrusted HTML manually, run dynamic code, or bypass Lightning Web Security or Content Security Policy.
- Add third-party libraries only with agreement, loaded through static resources. Never run arbitrary CDN code.

## Flow screen components

- Expose only the targets the feature needs, with typed, labelled design properties.
- Report output changes with `FlowAttributeChangeEvent`, navigate with the Flow navigation events available on the current screen, and implement `@api validate()` when the component takes part in screen validation.
- Never assume local state survives Back or re-entry.

## Pattern: wired read, guarded save, refresh

```js
import { LightningElement, api, wire } from "lwc";
import { refreshApex } from "@salesforce/apex";
import getQuote from "@salesforce/apex/ExtensionPricingService.getQuote"; // cacheable, read-only
import saveOffer from "@salesforce/apex/ExtensionPricingService.saveOffer"; // imperative, writes

export default class WarrantyExtensionOffer extends LightningElement {
  @api recordId;
  months = 12;
  discountPct = 0;
  quote;
  loadError;
  saveError;
  isSaving = false;
  wiredQuote; // the whole wire result, which refreshApex needs

  @wire(getQuote, { warrantyId: "$recordId", months: "$months" })
  handleQuote(result) {
    this.wiredQuote = result;
    this.quote = result.data;
    this.loadError = result.error
      ? "The price could not be loaded. Try again."
      : undefined;
  }

  get isLoading() {
    return !this.quote && !this.loadError;
  }

  handleMonthsChange(event) {
    this.months = Number(event.detail.value); // a reactive parameter, so the wire runs again
  }

  async handleSave() {
    if (this.isSaving) return; // a disabled button alone does not stop a second request
    this.isSaving = true;
    this.saveError = undefined;
    try {
      await saveOffer({
        warrantyId: this.recordId,
        months: this.months,
        discountPct: this.discountPct,
        submit: false
      });
      await refreshApex(this.wiredQuote);
    } catch (error) {
      // AuraHandledException messages are written to be safe to show.
      this.saveError =
        error?.body?.message ?? "The offer could not be saved. Try again.";
    } finally {
      this.isSaving = false;
    }
  }
}
```

```html
<template>
  <template lwc:if="{isLoading}">
    <lightning-spinner alternative-text="Loading price"></lightning-spinner>
  </template>
  <template lwc:elseif="{loadError}">
    <p role="alert">{loadError}</p>
  </template>
  <template lwc:else>
    <!-- length, discount and price inputs -->
    <template lwc:if="{saveError}">
      <p role="alert">{saveError}</p>
    </template>
    <lightning-button
      label="Save offer"
      onclick="{handleSave}"
      disabled="{isSaving}"
    ></lightning-button>
  </template>
</template>
```

For imperative reads, ignore superseded responses (fragment; imports omitted):

```js
latestRequestId = 0; // must start as a number, or ++ produces NaN and every response is dropped

async search(term) {
    const requestId = ++this.latestRequestId;
    const results = await findParts({ term });
    if (requestId !== this.latestRequestId) return; // a newer search has started
    this.results = results;
}
```

## Done when

- Jest tests, where configured, cover loading, empty, success, error, interactions, events, refresh, duplicate submission and stale responses, as they apply.
- The bundle, metadata targets, Apex access and permissions are complete. Manual placement and access assignments are listed as steps, not assumed done.
- Keyboard and screen-reader checks are listed as manual verification. Mocked tests do not prove server access.
