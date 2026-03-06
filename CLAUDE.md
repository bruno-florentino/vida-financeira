# CLAUDE.md

This file provides comprehensive guidance to Claude Code when working with Go (Backend) and Next.js/TypeScript (Frontend) in this repository.

## Core Development Philosophy

### KISS (Keep It Simple, Stupid)

Simplicity is the primary goal. In **Go**, prefer idiomatic and readable code over clever abstractions. In **Next.js**, keep components small and focused. Simple solutions are easier to test, maintain, and debug.

### YAGNI (You Aren't Gonna Need It)

Avoid building functionality on speculation. Do not create interfaces, generic types, or abstractions before they are actually needed. Implement only what is required for the current task.

### Design Principles

- **Dependency Inversion**: 
  - **Go**: High-level modules should depend on abstractions (interfaces). Follow the "Accept interfaces, return structs" pattern.
  - **Frontend**: Use Props or Context for dependency injection to keep components decoupled and testable.
- **Open/Closed Principle**: Software entities should be open for extension but closed for modification. Use composition in Go (embedding) and component composition in React.
- **Single Responsibility**: 
  - Each Go package or struct should have one clear purpose.
  - Each React component or Hook should solve a single UI or logic problem.
- **Fail Fast**: 
  - **Go Error Handling**: Always check `if err != nil` immediately. Do not ignore errors or defer their handling unnecessarily.
  - **Frontend Validation**: Use TypeScript and Zod to validate API data and user input at the boundaries to prevent inconsistent states.

## 🧱 Code Structure & Modularity

### File and Function Limits

- **Files:** Maximum **600 lines** per file. If it exceeds this, refactor by splitting into multiple files within the same package (Go) or new components (Next.js).
- **Functions/Methods:** Maximum **60-80 lines**. Go functions are naturally longer due to `if err != nil` checks, but must maintain a single responsibility.
- **Components:** React components should focus on a single UI responsibility. If a component exceeds 150 lines, split it into smaller sub-components.
- **Line Length:** Maximum **100 characters**. Enforced by `gofmt` for Go and `Prettier` for TypeScript.
- **Environments:** Use `go.mod` for backend and `package.json` for frontend. Always execute commands within their respective `/backend` or `/frontend` directories.

### Project Architecture

Follow a Monorepo structure with a clear separation between Business Logic (Go) and User Interface (Next.js). Tests must live next to the code they test (`_test.go` for Go and `.test.ts/tsx` for React).

```text
/
├── backend/                # Go Backend (API)
│   ├── cmd/api/main.go     # Entry point
│   ├── internal/           # Private code (Business Logic)
│   │   ├── auth/           # Auth Slice
│   │   │   ├── service.go
│   │   │   ├── handler.go
│   │   │   └── service_test.go
│   │   ├── users/          # User Slice
│   │   │   ├── user.go
│   │   │   └── user_test.go
│   │   └── platform/       # Shared (DB, Logger, Middleware)
│   │       ├── database.go
│   │       └── config.go
│   └── go.mod
│
├── frontend/               # Next.js Frontend
│   ├── src/
│   │   ├── app/            # App Router (Routes & Layouts)
│   │   │   ├── (auth)/     # Route Group: Auth
│   │   │   └── dashboard/  # Route: Dashboard
│   │   ├── components/     # UI Components
│   │   │   ├── ui/         # Atomic/Shared components (e.g., Shadcn)
│   │   │   └── features/   # Domain-specific components
│   │   ├── hooks/          # Custom Hooks & API Queries
│   │   └── lib/            # Utils, Zod Schemas, API Clients
│   └── package.json
```

Modularization Rules
Locality of Behavior (LoB): In Go, keep unit tests in the same directory as the source file.
Internal Directory: Use the internal/ directory in Go to ensure strict encapsulation of business logic.
Route Groups: In Next.js, use folder groups with parentheses (auth) to organize routes logically without affecting the URL.
Contract-Driven Development: Any change in Go structs used for API responses must be immediately updated in the Frontend TypeScript interfaces.

## 🛠️ Development Environment

### Package Management

This project uses **Go Modules** for the backend and **NPM/PNPM** for the frontend.

#### Backend (Go)
```bash
# Initialize module (if new)
go mod init ://github.com

# Sync and clean up dependencies
go mod tidy

# Add a package
go get ://github.com

# Update a package
go get -u ://github.com

# Run backend
go run cmd/api/main.go

# Run tests
go test ./...
```


#### Frontend (Next.js)

```bash
# Install dependencies
npm install

# Add a package (Production)
npm install lucide-react

# Add a development dependency
npm install -D tailwindcss-animate

# Remove a package
npm uninstall lodash

# Run development server
npm run dev

# Run linting and formatting
npm run lint
npm run format
```

### Environment Discipline
Context Awareness: Always check your current directory before running commands. Backend commands must be run inside /backend and frontend commands inside /frontend.
Dependency Integrity:
Go: Never edit go.mod or go.sum manually. Always use go get or go mod tidy.
Frontend: Never edit package.json dependencies manually. Always use npm install or npm uninstall.
Type Generation: If using tools like sqlc for Go or openapi-typescript for the frontend, run the generation commands immediately after schema changes.



### Development Commands

#### Backend (Go)
```bash
# Run all tests
go test ./...

# Run specific tests with verbose output
go test -v ./internal/auth/service_test.go

# Run tests with coverage
go test -coverprofile=coverage.out ./... && go tool cover -html=coverage.out

# Format code
gofmt -s -w .

# Lint and static analysis (requires golangci-lint)
golangci-lint run ./...

# Check for vulnerabilities
go nancy slsa

# Run the API locally
go run cmd/api/main.go
```

### Frontend (Next.js)

```bash
# Run all tests (assuming Vitest or Jest)
npm test

# Run specific tests with verbose output
npm test -- -v src/components/ui/button.test.tsx

# Run tests with coverage
npm test -- --coverage

# Format code
npm run format

# Check linting and type checking
npm run lint
npm run type-check

# Fix linting issues automatically
npm run lint -- --fix

# Run development server
npm run dev
```

### Development Discipline
Pre-commit Logic: Before committing, ensure go test ./... passes in the backend and npm run type-check passes in the frontend.
Dependency Cleanliness: Always run go mod tidy after adding or removing backend packages to keep the go.sum file clean.
Synchronized Checks: If a change affects the API contract, run the frontend type-check immediately to catch breaking changes.

## 📋 Style & Conventions

### Development Style Guide

#### Backend (Go)
- **Idiomatic Go**: Follow the official [Effective Go](https://go.dev) and [Go Code Review Comments](https://github.com).
- **Naming**: Use `camelCase` for internal variables and `PascalCase` for exported identifiers. Keep provider names short (e.g., `userSvc` instead of `userManagementService`).
- **Error Handling**: Never ignore errors. Use `fmt.Errorf("context: %w", err)` to wrap errors and maintain the stack trace.
- **Formatting**: Always use `gofmt` or `goimports`. Line length should be kept around 100 characters for readability.
- **Validation**: Use `struct tags` for JSON mapping and validation (e.g., `validate:"required"`).

#### Frontend (TypeScript/Next.js)
- **Naming**: Use `PascalCase` for components and interfaces, and `camelCase` for functions and variables.
- **TypeScript**: Always define interfaces/types for props and API responses. Avoid `any` at all costs.
- **Functional Components**: Use functional components with arrow functions. Prefer `interface` over `type` for public APIs/Props.
- **Strings & Quotes**: Use single quotes for strings in TS/JS and double quotes for HTML/JSX attributes.
- **Tailwind CSS**: Follow a consistent order for Tailwind classes (typically: layout -> spacing -> typography -> colors). Use `cn()` utility from `clsx` and `tailwind-merge` for conditional classes.
- **Data Validation**: Use `Zod` for schema validation, especially when handling form data or API results.

### Documentation Standards

Use idiomatic commenting styles for both Go and TypeScript to ensure clarity and IDE support.

#### Backend (Go)
Follow the [Go Doc Comments](https://go.dev) convention. Every exported identifier (functions, structs, interfaces) must have a comment starting with the name of the identifier.

```go
// CalculateDiscount calculates the discounted price for a product.
// It returns the final price or an error if validation fails.
//
// Parameters:
//   price: Original price of the product.
//   discountPercent: Discount percentage (0-100).
//   minAmount: Minimum allowed final price.
func CalculateDiscount(price float64, discountPercent float64, minAmount float64) (float64, error) {
    // Implementation here
}
```

### Frontend (TypeScript/Next.js)
Use JSDoc/TSDoc for shared utilities, complex hooks, and reusable UI components. Focus on describing props and return values.

´´´tsx
/**
 * Calculate the discounted price for a product.
 * 
 * @param price - Original price of the product
 * @param discountPercent - Discount percentage (0-100)
 * @param minAmount - Minimum allowed final price (defaults to 0.01)
 * @returns Final price after applying discount
 * @throws {Error} If discount_percent is not between 0 and 100
 */
export const calculateDiscount = (
  price: number,
  discountPercent: number,
  minAmount: number = 0.01
): number => {
  // Implementation here
};
´´´
### Documentation Discipline
Self-Documenting Code: Prioritize clear variable and function names over comments for internal logic.
Exported vs Internal: In Go, focus on documenting exported members (starting with uppercase). In Next.js, document shared library functions and complex business hooks.
READMEs: Maintain a README.md inside each major directory (/backend and /frontend) explaining its specific setup and architectural choices.


### Naming Conventions

Maintain strict naming consistency across both backend and frontend to ensure clarity and idiomatic code.

#### Backend (Go)
- **Exported Identifiers (Public):** `PascalCase` (e.g., `UserService`, `GetAllUsers`).
- **Unexported Identifiers (Private):** `camelCase` (e.g., `userRepository`, `fetchData`).
- **Variables and Functions:** `camelCase`.
- **Constants:** `PascalCase` (if exported) or `camelCase` (if internal). Avoid `UPPER_SNAKE_CASE` unless for external environment variables.
- **Interfaces:** Usually end in `er` (e.g., `Writer`, `Reader`, `Service`).
- **Receivers:** Short, 1-3 letter abbreviations of the struct name (e.g., `func (u *User) GetName()`).

#### Frontend (Next.js/TypeScript)
- **Components & Interfaces/Types:** `PascalCase` (e.g., `UserCard`, `AuthResponse`).
- **Variables & Functions:** `camelCase` (e.g., `isSubmitting`, `handleSubmit`).
- **Constants:** `UPPER_SNAKE_CASE` for truly global, static values (e.g., `API_BASE_URL`).
- **Files:** 
  - Components: `PascalCase` or `kebab-case` (consistent with the team).
  - Utils/Hooks: `camelCase` (e.g., `useAuth.ts`).
  - Routes (App Router): Always `page.tsx`, `layout.tsx`, `route.ts`.

### Naming Discipline

- **Acronyms:** In Go, keep acronyms in the same case (e.g., `ServeHTTP`, `UserID`, `APIURL`).
- **Booleans:** Prefix with `is`, `has`, `should`, or `can` (e.g., `isValid`, `hasPermission`).
- **Symmetry:** Use consistent names between Backend and Frontend for the same entities (e.g., if it's `invoice_id` in the DB, it should be `invoiceID` in Go and `invoiceId` in TS).

## 🧪 Testing Strategy

### Test-Driven Development (TDD)

1. **Write the test first** - Define expected behavior before implementation.
2. **Watch it fail** - Ensure the test actually tests something.
3. **Write minimal code** - Just enough to make the test pass.
4. **Refactor** - Improve code while keeping tests green.
5. **Repeat** - One test at a time.

### Testing Implementation

#### Backend (Go)
- **Standard Library:** Use the `testing` package. For assertions, use [testify/assert](https://github.com) for better readability.
- **Table-Driven Tests:** Prefer table-driven tests for multiple scenarios in the same function.
- **Mocking:** Use interfaces to mock external dependencies (DB, API) and tools like `mockery` or manual mocks.
- **Naming:** Test files must end in `_test.go`. Test functions must start with `Test` (e.g., `TestCalculateDiscount`).

#### Frontend (Next.js)
- **Unit/Integration:** Use [Vitest](https://vitest.dev) and [React Testing Library](https://testing-library.com).
- **E2E Testing:** Use [Playwright](https://playwright.dev) for critical user flows.
- **Component Testing:** Focus on user behavior (clicks, inputs) rather than internal implementation details.
- **Mocks:** Use [MSW (Mock Service Worker)](https://mswjs.io) to mock API responses during frontend development and testing.

### Testing Discipline

- **Locality:** Tests must live in the same directory as the code they test (`internal/auth/service_test.go` or `components/Button/Button.test.tsx`).
- **Isolation:** Tests should be independent. Ensure no side effects between test runs.
- **Coverage:** Aim for high coverage in business logic (services/hooks), but avoid testing 100% of UI boilerplate.
- **CI/CD:** Never push code that breaks `go test ./...` or `npm test`.


### Testing Best Practices

#### Backend (Go)
Use **Table-Driven Tests** to handle multiple scenarios efficiently and keep tests clean.

```go
func TestUpdateEmail(t *testing.T) {
    // Setup - Helper function as a factory
    setupUser := func() *User {
        return &User{ID: 123, Name: "Test User", Email: "test@example.com"}
    }

    tests := []struct {
        name          string
        newEmail      string
        wantErr       bool
        expectedError string
    }{
        {
            name:     "valid email update",
            newEmail: "new@example.com",
            wantErr:  false,
        },
        {
            name:          "invalid email format",
            newEmail:      "not-an-email",
            wantErr:       true,
            expectedError: "invalid email format",
        },
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            user := setupUser()
            err := user.UpdateEmail(tt.newEmail)
            
            if tt.wantErr {
                if err == nil || !strings.Contains(err.Error(), tt.expectedError) {
                    t.Errorf("expected error %v, got %v", tt.expectedError, err)
                }
                return
            }
            
            if err != nil {
                t.Fatalf("unexpected error: %v", err)
            }
            if user.Email != tt.newEmail {
                t.Errorf("expected email %v, got %v", tt.newEmail, user.Email)
            }
        })
    }
}
```

### Frontend (Next.js/TypeScript)
Use descriptive test names and React Testing Library to test behavior, not implementation.

```tsx
import { render, screen, fireEvent } from '@testing-library/react';
import { UserProfile } from './UserProfile';

// Descriptive test names following: "should [action] when [condition]"
describe('UserProfile Email Update', () => {
  const mockUser = { id: 123, name: 'Test User', email: 'test@example.com' };

  it('should update email when input is valid', async () => {
    render(<UserProfile user={mockUser} />);
    
    const input = screen.getByLabelText(/email/i);
    const button = screen.getByRole('button', { name: /save/i });

    fireEvent.change(input, { target: { value: 'new@example.com' } });
    fireEvent.click(button);

    expect(await screen.findByText('new@example.com')).toBeInTheDocument();
  });

  it('should show error message when email format is invalid', async () => {
    render(<UserProfile user={mockUser} />);
    
    const input = screen.getByLabelText(/email/i);
    fireEvent.change(input, { target: { value: 'invalid-email' } });
    fireEvent.click(screen.getByRole('button', { name: /save/i }));

    expect(await screen.findByText(/invalid email format/i)).toBeInTheDocument();
  });
});
```

### Testing Discipline
Descriptive Names: Always use names that explain the "what" and "why" (e.g., Test_UpdateEmail_FailsOnInvalidFormat).
Edge Cases: Explicitly test empty strings, null values, and boundary conditions (like max character limits).
No Global State: Ensure each test is isolated. Reset database or mocks before each test run.
Assertion Clarity: Use assert or require from testify in Go to make failure messages readable.

### Test Organization

- **Unit Tests:** Focus on testing individual functions, structs, and logic in isolation. Use mocks for dependencies.
- **Integration Tests:** Test the interaction between components, such as a Service calling a Repository or an API Handler hitting a real (or containerized) database.
- **End-to-End (E2E) Tests:** Use **Playwright** to test complete user workflows from the frontend to the backend database.
- **Locality:** Always keep test files next to the code they test:
  - **Go:** `service.go` and `service_test.go` in the same folder.
  - **Next.js:** `Button.tsx` and `Button.test.tsx` (or inside a local `__tests__` folder).
- **Shared Helpers:**
  - **Go:** Use a `testutils` package or a `testing_main_test.go` file for shared setup/teardown logic.
  - **Frontend:** Use a `src/testing` or `src/lib/test-utils.tsx` file for custom renderers and shared MSW handlers.
- **Coverage:** Aim for **80%+ code coverage** in core business logic (Internal/Services in Go and Hooks/Utils in Next.js). Prioritize quality of assertions over raw coverage percentage.

## 🚨 Error Handling

### Error Handling Best Practices

#### Backend (Go)
In Go, errors are values. Avoid `panic`. Use custom error types and wrapping for domain-specific logic.

```go
// Define domain-specific errors using errors.New or custom structs
var ErrPaymentFailed = errors.New("payment failed")

type InsufficientFundsError struct {
    Required  float64
    Available float64
}

func (e *InsufficientFundsError) Error() string {
    return fmt.Sprintf("insufficient funds: required %.2f, available %.2f", e.Required, e.Available)
}

// Explicit error handling pattern
func ProcessPayment(amount float64) error {
    available, err := getBalance()
    if err != nil {
        return fmt.Errorf("failed to get balance: %w", err) // Wrap error
    }

    if available < amount {
        return &InsufficientFundsError{Required: amount, Available: available}
    }
    
    return nil
}

// Usage with errors.As or errors.Is
if err := ProcessPayment(100.0); err != nil {
    var insufErr *InsufficientFundsError
    if errors.As(err, &insufErr) {
        log.Printf("Warning: %v", err)
        return
    }
    log.Printf("Critical Error: %v", err)
}
```

### Frontend (Next.js/TypeScript)
Use Zod for validation errors and Result patterns or try/catch in Server Actions/Hooks.

```typescript
// Schema validation with Zod
const PaymentSchema = z.object({
  amount: z.number().positive(),
});

export const processPayment = async (data: unknown) => {
  const result = PaymentSchema.safeParse(data);
  if (!result.success) {
    return { success: false, errors: result.error.flatten() };
  }

  try {
    await api.post('/payments', result.data);
  } catch (error) {
    // Handle global or specific API errors
    return { success: false, message: "Payment service unavailable" };
  }
};
```

### Resource Management (Transactions)
Instead of Context Managers, use Defer in Go for cleanup and Closures/Callbacks for transactions.

```go
// Database transaction pattern in Go
func (r *Repository) WithTransaction(fn func(tx *sql.Tx) error) error {
    tx, err := r.db.Begin()
    if err != nil {
        return err
    }
    
    // Defer rollback (it does nothing if already committed)
    defer tx.Rollback()
    
    if err := fn(tx); err != nil {
        return err
    }
    
    return tx.Commit()
}
```

### Error Discipline
Contextualize Errors: Always provide context when returning an error in Go: fmt.Errorf("user service: %w", err).
No Silent Failures: Never leave an empty catch block or an ignored _ = function().
User-Facing Messages: Map internal technical errors to friendly, obfuscated messages before sending them to the Frontend.
Panic Policy: Only use panic for unrecoverable system states (e.g., failed to load mandatory config on startup).

### Logging Strategy

#### Backend (Go)
Use the standard **`slog`** package for structured logging (JSON in production, Text in development).

```go
import "log/slog"

// Configure structured logging (usually in main.go)
logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
slog.SetDefault(logger)

// Log with context and attributes
slog.Info("processing payment",
    slog.String("user_id", userID),
    slog.Float64("amount", amount),
)

// Middleware pattern for entry/exit/timing (instead of decorators)
func LoggingMiddleware(next http.Handler) http.Handler {
    return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
        start := time.Now()
        slog.Debug("request started", "method", r.Method, "path", r.URL.Path)
        
        next.ServeHTTP(w, r)
        
        slog.Debug("request completed", 
            "duration", time.Since(start),
            "method", r.Method,
        )
    })
}
```

### Frontend (Next.js)
Use a consistent logging utility that handles both Server-Side (Node.js) and Client-Side (Browser).

```typescript
// src/lib/logger.ts
export const logger = {
  info: (msg: string, data?: object) => {
    console.info(`[INFO] ${msg}`, data || '');
    // In production, send to Axiom/Sentry/Datadog here
  },
  error: (msg: string, error?: unknown) => {
    console.error(`[ERROR] ${msg}`, error);
    // Trigger error reporting (e.g., Sentry.captureException)
  },
  debug: (msg: string, data?: object) => {
    if (process.env.NODE_ENV !== 'production') {
      console.debug(`[DEBUG] ${msg}`, data || '');
    }
  }
};
```

### Logging Discipline
Structured Output: Always prefer key-value pairs over string formatting (e.g., slog.Info("msg", "key", val) instead of fmt.Printf).
No PII: Never log Personally Identifiable Information (passwords, credit card numbers, full addresses).
Log Levels:
    DEBUG: Verbose info for development.
    INFO: General application flow (startup, major actions).
    WARN: Recoverable issues (retries, degraded performance).
    ERROR: Unrecoverable issues that need attention but don't crash the app.
Trace IDs: In the backend, propagate a RequestID through the context.Context to correlate logs across multiple services or functions.

## 🔧 Configuration Management

### Environment Variables and Settings

#### Backend (Go)
Use structs with environment tags for validation and type-safe access. Avoid global state; pass settings via Dependency Injection.

```go
type Settings struct {
    AppName        string `env:"APP_NAME" envDefault:"MyApp"`
    Debug          bool   `env:"DEBUG" envDefault:"false"`
    DatabaseURL    string `env:"DATABASE_URL,required"`
    RedisURL       string `env:"REDIS_URL" envDefault:"redis://localhost:6379"`
    APIKey         string `env:"API_KEY,required"`
    MaxConnections int    `env:"MAX_CONNECTIONS" envDefault:"100"`
}

// LoadSettings initializes and validates configuration at startup
func LoadSettings() (*Settings, error) {
    cfg := &Settings{}
    if err := env.Parse(cfg); err != nil {
        return nil, fmt.Errorf("config: %w", err)
    }
    return cfg, nil
}

// Usage in main.go
cfg, err := LoadSettings()
if err != nil {
    log.Fatalf("Fatal: %v", err)
}
```

### Frontend (Next.js)
Leverage Next.js built-in environment variable support and Zod for client-side type safety.

```typescript
// src/lib/env.ts
import { z } from 'zod';

const envSchema = z.object({
  NEXT_PUBLIC_API_URL: z.string().url(),
  NEXT_PUBLIC_APP_NAME: z.string().default('MyApp'),
  // Server-side only variables (no NEXT_PUBLIC_ prefix)
  DATABASE_URL: z.string().optional(), 
});

export const env = envSchema.parse({
  NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL,
  NEXT_PUBLIC_APP_NAME: process.env.NEXT_PUBLIC_APP_NAME,
  DATABASE_URL: process.env.DATABASE_URL,
});
```

## 🏗️ Data Models and Validation

### Data Modeling and Validation Patterns

#### Backend (Go)
Use structs with `json` tags for serialization and `validate` tags for business rules. Define separate structs for Input (Create/Update) and Output (Domain/Database) to maintain the API contract.

```go
import (
    "time"
    "://github.com"
)

// ProductBase represents common fields for a product
type ProductBase struct {
    Name        string   `json:"name" validate:"required,min=1,max=255"`
    Description *string  `json:"description"`
    Price       float64  `json:"price" validate:"required,gt=0,lte=1000000"`
    Category    string   `json:"category" validate:"required"`
    Tags        []string `json:"tags"`
}

// ProductCreate is used for creating new products
type ProductCreate struct {
    ProductBase
}

// ProductUpdate is used for updates - pointers allow for partial updates (nullability)
type ProductUpdate struct {
    Name        *string   `json:"name,omitempty" validate:"omitempty,min=1,max=255"`
    Description *string   `json:"description,omitempty"`
    Price       *float64  `json:"price,omitempty" validate:"omitempty,gt=0,lte=1000000"`
    Category    *string   `json:"category,omitempty"`
    Tags        *[]string `json:"tags,omitempty"`
}

// Product represents the full entity in the database
type Product struct {
    ProductBase
    ID        int64     `json:"id"`
    CreatedAt time.Time `json:"created_at"`
    UpdatedAt time.Time `json:"updated_at"`
    IsActive  bool      `json:"is_active"`
}
```

## Frontend (Next.js/TypeScript)
Use Zod to mirror backend validation. This ensures the UI catches errors before the request is even sent.

```typescript
import { z } from 'zod';

// Base Schema
export const ProductSchema = z.object({
  name: z.string().min(1).max(255),
  description: z.string().optional().nullable(),
  price: z.number().gt(0).lte(1000000),
  category: z.string(),
  tags: z.array(z.string()).default([]),
});

// Create Schema
export const ProductCreateSchema = ProductSchema;

// Update Schema (Partial)
export const ProductUpdateSchema = ProductSchema.partial();

// Infer types from schemas
export type ProductCreateInput = z.infer<typeof ProductCreateSchema>;
export type ProductUpdateInput = z.infer<typeof ProductUpdateSchema>;

export interface Product extends z.infer<typeof ProductSchema> {
  id: number;
  created_at: string; // ISO string
  updated_at: string;
  is_active: boolean;
}
```

Data Integrity Discipline
Strict Typing: Never use interface{} in Go or any in TypeScript for data models.
Pointer Semantics: In Go, use pointers (e.g., *string) in Update structs to distinguish between "field not provided" (nil) and "empty value" ("").
Single Source of Truth: If the API contract changes in Go, immediately update the Zod schema in the Frontend.
Fail Early: Validate structs immediately after unmarshaling JSON in Go using a validator instance. In Next.js, validate form data using Zod before calling Server Actions or API routes.


## 🔄 Git Workflow

### Branch Strategy

- `main` - Production-ready code. Only merged via Pull Request after passing all CI checks.
- `develop` - Integration branch for features. Main target for feature merges.
- `feature/*` - New features (e.g., `feature/user-auth`, `feature/payment-gateway`).
- `fix/*` - Bug fixes (e.g., `fix/header-overflow`, `fix/api-timeout`).
- `docs/*` - Documentation updates for the codebase or API.
- `refactor/*` - Code refactoring without changing behavior (e.g., `refactor/clean-internal-auth`).
- `test/*` - Test additions or fixes for Backend (Go) or Frontend (Next.js).

### Commit Convention

Follow [Conventional Commits](https://www.conventionalcommits.org) to keep history clean and searchable:

- `feat:` A new feature for the user.
- `fix:` A bug fix for the user.
- `docs:` Documentation changes only.
- `style:` Changes that do not affect the meaning of the code (white-space, formatting).
- `refactor:` A code change that neither fixes a bug nor adds a feature.
- `perf:` A code change that improves performance.
- `test:` Adding missing tests or correcting existing tests.
- `chore:` Changes to the build process or auxiliary tools and libraries.

### Git Discipline

- **Context Isolation:** Avoid mixing Backend and Frontend changes in the same commit unless they are part of the same atomic feature/contract update.
- **Commit Small:** Prefer frequent, small commits over "mega-commits" that combine multiple responsibilities.
- **Sync Often:** Pull from `develop` or `main` frequently to minimize merge conflicts, especially in a Monorepo.
- **Pre-commit Checks:** Before pushing, ensure the Go Backend compiles (`go build ./...`) and the Next.js Frontend passes linting (`npm run lint`).

### Commit Message Format

**IMPORTANT:** Never include "Claude Code", "written by AI", or similar references in commit messages.

```text
<type>(<scope>): <subject>

<body>

<footer>
```

Types: feat, fix, docs, style, refactor, test, chore, perf
Scopes: backend, frontend, auth, db, api, ui, config

Example:
```text
feat(auth): add two-factor authentication

- Implement TOTP generation and validation in Go backend
- Add QR code generation for authenticator apps in Next.js
- Update user model with 2FA fields in database

Closes #123
```

### 🗄️ Database Naming Standards
Entity-Specific Primary Keys
All database tables must use entity-specific primary keys instead of a generic id column for clarity and consistency across the Go structs and SQL queries:

```sql
-- ✅ STANDARDIZED: Entity-specific primary keys
users.user_id UUID PRIMARY KEY DEFAULT gen_random_uuid()
sessions.session_id UUID PRIMARY KEY DEFAULT gen_random_uuid()
products.product_id UUID PRIMARY KEY DEFAULT gen_random_uuid()
orders.order_id UUID PRIMARY KEY DEFAULT gen_random_uuid()
metrics.metric_id UUID PRIMARY KEY DEFAULT gen_random_uuid()
```

### Naming Conventions
Table Names: Use plural snake_case (e.g., users, user_profiles).
Column Names: Use snake_case (e.g., created_at, is_active).
Foreign Keys: Use entity_id format (e.g., order_id in the payments table).
Indexes: Follow the pattern idx_{table}_{column} (e.g., idx_users_email).
Database Discipline (Go + SQL)
Migrations: Use a migration tool (like Atlas, Golang-migrate, or Goose). Never apply manual schema changes.
SQLC/Raw SQL: If using sqlc or raw SQL, ensure the query names match the function intent (e.g., -- name: GetUserByID :one).
Nullable Fields: Prefer NOT NULL with sensible defaults. If a field must be nullable, use *type in Go or sql.NullString to handle it safely.

### Field Naming Conventions

Follow these strict naming patterns for database columns to ensure the Go `sqlc` or `ent` generators produce predictable and idiomatic code.

#### Standard Column Patterns
```sql
-- Primary keys: {entity}_id
user_id UUID PRIMARY KEY, 
order_id UUID PRIMARY KEY

-- Foreign keys: {referenced_entity}_id
user_id REFERENCES users(user_id),
agency_id REFERENCES agencies(agency_id)

-- Timestamps: {action}_at (always use timestamptz)
created_at, updated_at, started_at, expires_at

-- Booleans: is_{state} (or has_{property})
is_connected, is_active, has_priority

-- Counts/Amounts: {entity}_count or {property}_amount
message_count, lead_count, total_amount

-- Durations: {property}_{unit}
duration_seconds, timeout_ms, retry_interval_minutes
```

### Database Mapping Discipline
Go Struct Tags: Database columns in snake_case must map to Go struct fields in PascalCase using tags: json:"user_id" db:"user_id".
Consistency: If a column is session_id in the database, it must be SessionID in Go and sessionId in the Next.js TypeScript types.
Nullability: For NULL columns in SQL, use pointers in Go (e.g., *string) or sql.NullString to avoid zero-value ambiguity.
Type Safety: Use UUID types in the database and google/uuid package in Go for primary keys to prevent ID exhaustion and improve security over sequential integers.

### Repository Pattern & Generics

In **Go**, we use Generics to create standardized repositories that automatically handle entities based on our naming conventions (e.g., `user_id` for table `users`).

```go
// ✅ STANDARDIZED: Generic Repository pattern in Go
type BaseRepository[T any] struct {
    db        *sql.DB
    tableName string
    pkName    string
}

// NewRepository auto-derives table and PK based on conventions
// Example: NewRepository[User](db, "users", "user_id")
func NewRepository[T any](db *sql.DB, table string, pk string) *BaseRepository[T] {
    return &BaseRepository[T]{
        db:        db,
        tableName: table,
        pkName:    pk,
    }
}

// Usage in Internal Services:
type UserRepository struct {
    *BaseRepository[User]
}

func NewUserRepository(db *sql.DB) *UserRepository {
    return &UserRepository{
        BaseRepository: NewRepository[User](db, "users", "user_id"),
    }
}
```

### Benefits:
✅ Self-documenting schema: The repository definition explicitly states its table and primary key.
✅ Clear foreign key relationships: Following the {entity}_id pattern makes joins predictable for the AI.
✅ Type Safety: Generics ensure that a UserRepository only handles User structs, preventing runtime type errors.
✅ Consistent entity mapping: Eliminates the need to manually override basic CRUD methods for every new entity.

### Repository Discipline
Interface-First: Always define a Repository interface (e.g., type UserRepository interface { ... }) to allow easy mocking in unit tests.
Query Responsibility: Keep raw SQL or sqlc generated queries strictly inside the repository layer. Services should never see SQL.
Transaction Propagation: If a service needs to execute multiple repository calls in a single transaction, pass the *sql.Tx or a context-based transaction handler.

### Model-Database Alignment

Models must mirror database fields exactly to eliminate field mapping complexity and ensure the Go compiler and database driver stay in sync.

#### Backend (Go)
Use explicit `db` and `json` tags that match the database column names exactly.

```go
// ✅ STANDARDIZED: Models mirror database exactly
type Lead struct {
    LeadID    uuid.UUID `db:"lead_id" json:"lead_id"`       // Matches database field
    SessionID uuid.UUID `db:"session_id" json:"session_id"` // Matches database field
    AgencyID  string    `db:"agency_id" json:"agency_id"`   // Matches database field
    CreatedAt time.Time `db:"created_at" json:"created_at"` // Matches database field
    
    // Use pointers for optional database fields (NULLable)
    Metadata  *string   `db:"metadata" json:"metadata"`
}
```

### Frontend (TypeScript)
Interfaces should reflect the exact json output from the Go API.

```typescript
// ✅ STANDARDIZED: Interface mirrors API response
export interface Lead {
  lead_id: string;      // UUID as string
  session_id: string;   // UUID as string
  agency_id: string;
  created_at: string;   // ISO 8601 string
  metadata?: string | null;
}
```

### Alignment Discipline
No Alias Generators: Never use alias generators or automatic camelCase-to-snake_case conversion. Explicitly define field names in Go tags.
UUID Priority: Use uuid.UUID for all ID fields to match the database's UUID type.
Zero Value vs. Null: Use pointers (e.g., *int, *string) in Go models for any field that is nullable in the database to avoid zero-value ambiguity.
Time Accuracy: Always use time.Time in Go and timestamptz in PostgreSQL to ensure timezone consistency.

### API Route Standards

Follow strict RESTful patterns and consistent parameter naming across both Backend (Go) and Frontend (Next.js).

#### Backend (Go)
Use a structured router (e.g., `chi.Router`) to define resource-based endpoints.

```go
// ✅ STANDARDIZED: RESTful with consistent parameter naming
r.Route("/api/v1/leads", func(r chi.Router) {
    r.Post("/", CreateLead)                   // POST /api/v1/leads
    r.Get("/", ListLeads)                     // GET /api/v1/leads
    
    r.Route("/{leadID}", func(r chi.Router) {
        r.Get("/", GetLead)                   // GET /api/v1/leads/{leadID}
        r.Put("/", UpdateLead)                // PUT /api/v1/leads/{leadID}
        r.Delete("/", DeleteLead)             // DELETE /api/v1/leads/{leadID}
        
        // Sub-resources
        r.Get("/messages", ListLeadMessages)  // GET /api/v1/leads/{leadID}/messages
    })
    
    // Resource filtering by parent
    r.Get("/agency/{agencyID}", ListByAgency) // GET /api/v1/leads/agency/{agencyID}
})
```

### Frontend (Next.js)
Maintain the same structure in your API client or hooks to match the backend expectations.

```typescript
// Example: API Client Pattern
const api = {
  leads: {
    get: (leadId: string) => `/api/v1/leads/${leadId}`,
    update: (leadId: string) => `/api/v1/leads/${leadId}`,
    listMessages: (leadId: string) => `/api/v1/leads/${leadId}/messages`,
    listByAgency: (agencyId: string) => `/api/v1/leads/agency/${agencyId}`,
  }
};
```

### Route Discipline
Plural Nouns: Use plural nouns for resources (e.g., /leads instead of /lead).
Path Parameters: Use camelCase for path parameters in Go (e.g., {leadID}) and match them exactly in your handler functions.
Versioning: Always prefix routes with /api/v1/ to allow for future breaking changes without affecting current clients.
Method Intent:
    GET: Read data (no side effects).
    POST: Create new resources.
    PUT: Replace/Update entire resources.
    PATCH: Partial updates.
    DELETE: Remove resources.
Consistency: For more details on identifiers, refer to NAMING_CONVENTIONS.md.

## 📝 Documentation Standards

### Code Documentation

- **Package Documentation**: Every Go package must have a comment at the top of the file (or in a `doc.go` file) explaining its purpose.
- **Public Identifiers**: All exported functions, structs, interfaces, and variables in Go (starting with Uppercase) must have a comment starting with the identifier name.
- **Component Documentation**: In Next.js, use TSDoc/JSDoc for shared UI components and complex Custom Hooks, clearly defining Props and return values.
- **Complex Logic**: Use inline comments with a `// Reason:` prefix to explain *why* a particular implementation was chosen for non-obvious logic.
- **README.md**: Keep a `README.md` in the root and within `/backend` and `/frontend` updated with setup instructions, environment variables, and usage examples.
- **CHANGELOG.md**: Maintain a `CHANGELOG.md` following [Keep a Changelog](https://keepachangelog.com) standards to track versions and breaking changes.

### Inline Comment Example (Go)

```go
// ProcessOrder handles the payment and fulfillment logic.
func ProcessOrder(orderID string) error {
    // Reason: We use a mutex here to prevent double-charging 
    // during concurrent rapid-fire requests from the same user.
    mu.Lock()
    defer mu.Unlock()
    
    // Implementation...
}
```

### Inline Comment Example (TypeScript)

```tsx
const calculateTotal = (items: Item[]) => {
  // Reason: Rounding to 2 decimal places to match the 
  // Stripe API expectations for cent-based calculations.
  return Math.round(sum(items) * 100) / 100;
};
```

### API Documentation

#### Backend (Go)
Use **swag** or **OpenAPI/Swagger** comments on handlers to ensure the API is self-documenting. Every endpoint must include summary, description, and status codes.

```go
// ListProducts retrieves products with optional filtering.
// @Summary List all products
// @Description Retrieve a paginated list of all active products
// @Tags products
// @Accept json
// @Produce json
// @Param skip query int false "Number of products to skip (for pagination)" default(0)
// @Param limit query int false "Maximum number of products to return" default(100)
// @Param category query string false "Filter by product category"
// @Success 200 {array} Product
// @Failure 400 {object} ErrorResponse
// @Router /api/v1/products [get]
func (h *ProductHandler) ListProducts(w http.ResponseWriter, r *http.Request) {
    // Implementation
}
```

### Frontend (Next.js/TypeScript)
Document API clients and hooks using TSDoc, focusing on parameters and the expected shape of the response.
```tsx
/**
 * Retrieve products with optional filtering.
 * 
 * @param params - Object containing skip, limit, and optional category.
 * @returns A promise that resolves to a list of Product entities.
 * 
 * @example
 * const products = await listProducts({ limit: 10, category: 'electronics' });
 */
export const listProducts = async (params: {
  skip?: number;
  limit?: number;
  category?: string;
}): Promise<Product[]> => {
  // Implementation using fetch or axios
};
```

### Documentation Discipline
Self-Documenting Schemas: Ensure Go structs and TypeScript interfaces match the API documentation exactly.
Status Codes: Always document common error codes (400, 401, 403, 404, 500) so the frontend knows what to expect.
Syncing: If the API path or parameters change in the Go code, the Swagger comments and the Frontend API client must be updated in the same task.
Contract First: When starting a new feature, have Claude Code generate the Swagger comments/contract before writing the actual implementation logic.


## 🚀 Performance Considerations

### Optimization Guidelines

#### Backend (Go)
- **Profile before optimizing**: Use the standard **`net/http/pprof`** for CPU and memory profiling. Never optimize based on assumptions.
- **Concurrency (Goroutines)**: Use `go` routines and `channels` for I/O-bound operations. Always manage lifecycle with `context.Context` to prevent goroutine leaks.
- **Sync Pool**: Use `sync.Pool` for frequently allocated/deallocated objects to reduce GC (Garbage Collector) pressure.
- **Streaming**: Prefer `io.Reader` and `io.Writer` for handling large datasets or files instead of loading everything into memory.
- **Database Caching**: Use **Redis** for expensive queries and `lru` in-memory cache only for static/semi-static configuration data.

#### Frontend (Next.js)
- **Server Components (RSC)**: Fetch data on the server by default to reduce client-size JavaScript bundles and improve Time to Interactive (TTI).
- **Image Optimization**: Always use the Next.js `next/image` component for automatic resizing, WebP conversion, and lazy loading.
- **Memoization**: Use `useMemo` and `useCallback` for expensive computations on the client, and `React.cache()` for deduplicating data fetches on the server.
- **Dynamic Imports**: Use `next/dynamic` to lazy-load heavy client components that are not needed for the initial paint.

### Performance Discipline

- **N+1 Queries**: Always check for N+1 issues in Go handlers. Use "Join" or "In-clause" queries instead of looping over database calls.
- **Bundle Size**: Monitor the frontend bundle size. Avoid importing large libraries (like `lodash` or `moment`) if a smaller alternative or native JS exists.
- **Connection Pooling**: Configure `SetMaxOpenConns` and `SetMaxIdleConns` in the Go database driver to match your load expectations.
- **Stale-While-Revalidate**: Use `revalidateTag` or `revalidatePath` in Next.js to keep data fresh without sacrificing performance.


### Example Optimization Patterns

#### Backend (Go)
Use **Goroutines**, **Channels**, and **Buffered I/O** for high-performance data processing. Use `sync.Map` or dedicated cache libraries for expensive computations.

```go
// 1. Caching expensive computations
var computationCache sync.Map

func GetExpensiveCalculation(n int) int {
    if val, ok := computationCache.Load(n); ok {
        return val.(int)
    }
    result := performComplexComputation(n)
    computationCache.Store(n, result)
    return result
}

// 2. Processing large datasets with streaming (No memory bloat)
func ProcessLargeDataset(filePath string) <-chan Data {
    out := make(chan Data)
    
    go func() {
        defer close(out)
        file, _ := os.Open(filePath)
        defer file.Close()
        
        scanner := bufio.NewScanner(file)
        for scanner.Scan() {
            var item Data
            json.Unmarshal(scanner.Bytes(), &item)
            out <- processItem(item)
        }
    }()
    
    return out
}
```

### Frontend (Next.js)
Use Server-side Caching with React.cache and Streaming with Suspense.

```tsx
// 1. Request Memoization (Server-side)
import { cache } from 'react'

export const getExpensiveData = cache(async (id: string) => {
  const data = await db.query(id); // Deduplicated within the same render pass
  return data;
});

// 2. Streaming UI with Suspense
import { Suspense } from 'react';

export default function Page() {
  return (
    <main>
      <h1>Dashboard</h1>
      <Suspense fallback={<Skeleton />}>
        <HeavyDataComponent /> {/* Streams to client as soon as data is ready */}
      </Suspense>
    </main>
  );
}
```

### Optimization Discipline
Concurrency Control: In Go, always use a semaphore (buffered channel) or a Worker Pool when spawning thousands of goroutines to prevent resource exhaustion.
Pre-allocation: In Go, pre-allocate slices with make([]T, 0, capacity) if the size is known to avoid multiple re-allocations.
Client-side Throttling: Use use-debounce or similar hooks in Next.js for search inputs to prevent excessive API calls.
Database Indexing: Ensure every WHERE clause in your Go repository matches an index in the database. Use EXPLAIN ANALYZE to verify.

## 🛡️ Security Best Practices

### Security Guidelines

#### Backend (Go)
- **Secret Management**: Never commit secrets to the repository. Use environment variables and load them via the configuration struct defined in `internal/config`.
- **SQL Injection Prevention**: Always use parameterized queries or an ORM/SQL generator (like `sqlc`) that handles parameters safely. Never concatenate strings to build SQL queries.
- **Input Validation**: Validate every incoming request struct using the `go-playground/validator` package before processing any business logic.
- **Rate Limiting**: Implement middleware (e.g., `go-chi/httprate`) for all public API endpoints to prevent Brute Force and DoS attacks.
- **CSRF & CORS**: Configure strict CORS policies in Go to allow only the specific Frontend origin. Use CSRF tokens for state-changing operations if not using strictly JWT/Bearer auth.

#### Frontend (Next.js)
- **XSS Protection**: Next.js automatically escapes content, but avoid using `dangerouslySetInnerHTML` unless absolutely necessary and sanitized with `dompurify`.
- **Environment Variables**: Use `NEXT_PUBLIC_` prefix only for non-sensitive data. Keep API keys and secrets in non-prefixed variables to ensure they stay on the server.
- **Authentication**: Use established libraries like **Auth.js (NextAuth)** or **Clerk** to handle session management, OAuth, and JWT rotation.
- **Secure Headers**: Implement security headers (CSP, HSTS, X-Content-Type-Options) via `next.config.js` or middleware.

### Security Discipline

- **Dependency Auditing**: Regularly run `go nancy` for the backend and `npm audit` for the frontend to identify and fix vulnerable packages.
- **Least Privilege**: Ensure the database user used by the Go application has only the minimum necessary permissions (e.g., no `DROP TABLE` rights in production).
- **Authentication in Every Layer**: Always verify user identity in Go handlers, even if the Frontend has already checked it. Never trust the client.
- **Secure Cookies**: Use `HttpOnly`, `Secure`, and `SameSite=Strict` flags for all sensitive cookies.
- **HTTPS Everywhere**: Force HTTPS in production and ensure all external API communications from the Go backend use TLS 1.2+.

### Example Security Implementation

#### Backend (Go)
Use the official `crypto` sub-packages for hashing and random numbers. Avoid third-party wrappers unless they are widely audited.

```go
import (
    "crypto/rand"
    "encoding/util"
    "fmt"
    "golang.org/x/crypto/bcrypt"
)

// HashPassword hashes a password using bcrypt with a default cost.
func HashPassword(password string) (string, error) {
    bytes, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
    if err != nil {
        return "", fmt.Errorf("failed to hash password: %w", err)
    }
    return string(bytes), nil
}

// VerifyPassword checks a plain password against its bcrypt hash.
func VerifyPassword(plainPassword, hashedPassword string) bool {
    err := bcrypt.CompareHashAndPassword([]byte(hashedPassword), []byte(plainPassword))
    return err == nil
}

// GenerateSecureToken creates a cryptographically secure random token (URL-safe).
func GenerateSecureToken(length int) (string, error) {
    b := make([]byte, length)
    if _, err := rand.Read(b); err != nil {
        return "", fmt.Errorf("failed to generate secure token: %w", err)
    }
    return base64.URLEncoding.EncodeToString(b), nil
}
```

### Frontend (Next.js)
Always use Environment Variables for sensitive client-side keys and ensure they are only accessible in the correct context.
```typescript
// src/lib/auth-utils.ts
import { z } from 'zod';

// Never store raw passwords or sensitive logic on the client.
// Use Zod to enforce strong password patterns during registration.
export const PasswordSchema = z
  .string()
  .min(12, "Password must be at least 12 characters")
  .regex(/[A-Z]/, "Password must contain at least one uppercase letter")
  .regex(/[0-9]/, "Password must contain at least one number")
  .regex(/[^a-zA-Z0-9]/, "Password must contain at least one special character");

// Environment Variable Protection
export const getApiKey = () => {
  const apiKey = process.env.NEXT_PUBLIC_CLIENT_API_KEY;
  if (!apiKey) {
    throw new Error("Missing Client API Key environment variable");
  }
  return apiKey;
};
```

### Security Discipline
Bcrypt Cost: In Go, use bcrypt.DefaultCost (10) for a good balance between security and performance, or increase it if the hardware allows.
Crypto/Rand: Never use math/rand for security-sensitive operations (tokens, passwords, salts); always use crypto/rand.
Validation Symmetry: Validate password complexity on the Frontend (Next.js) for immediate UX feedback and re-validate on the Backend (Go) for absolute security.
Timing Attacks: Use crypto/subtle.ConstantTimeCompare in Go when comparing sensitive values like API keys or tokens to prevent timing-based side-channel attacks.


## 🔍 Debugging Tools

### Debugging Commands

#### Backend (Go)
Use **Delve (dlv)** for interactive debugging and the standard **pprof** for resource profiling.

```bash
# Install Delve for interactive debugging
go install ://github.com

# Start interactive debug session
dlv debug ./backend/cmd/api/main.go

# Memory and CPU profiling (Standard Library)
# In code: import _ "net/http/pprof"
go tool pprof http://localhost:8080/debug/pprof/heap
go tool pprof http://localhost:8080/debug/pprof/profile

# Trace execution for goroutine analysis
go tool trace trace.out
```

### Frontend (Next.js)
Use Node.js built-in inspector for Server Components and Browser DevTools for Client Components.

```bash
# Debug Next.js Server Side (Server Components / Actions)
NODE_OPTIONS='--inspect' npm run dev

# Client-side debugging
# Use React Developer Tools (Browser Extension)
# Use "debugger;" statement in Client Components
```

### Debugging Discipline
Structured Panics: In Go, use recover() in middlewares to log stack traces without crashing the entire server.
Traceparent/Correlation IDs: Ensure every log entry includes a RequestID to trace a single user flow through multiple functions.
Hydration Errors: In Next.js, treat hydration warnings as errors. They often hide logic bugs between Server and Client rendering.
Source Maps: Ensure source maps are enabled in development for both Go (via -gcflags="all=-N -l") and Next.js to see original code in stack traces.
Network Inspection: Use the "Network" tab in browser devtools to inspect the exact JSON payload being sent to/from the Go API.


## 📊 Monitoring and Observability

### Structured Logging

#### Backend (Go)
Use the standard **`log/slog`** package for high-performance structured logging. Always include contextual attributes instead of formatting strings.

```go
import "log/slog"

// Initialize structured logger (JSON for production)
logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))

// Log with context
logger.Info(
    "payment_processed",
    slog.String("user_id", user.ID),
    slog.Float64("amount", amount),
    slog.String("currency", "USD"),
    slog.Duration("processing_time", duration),
)
```

### Frontend (Next.js)
Use a centralized logger that supports structured data and integrates with observability providers (e.g., Sentry, Axiom).
```typescript
// src/lib/logger.ts
export const logger = {
  info: (event: string, context: Record<string, any>) => {
    console.info(JSON.stringify({ event, level: 'info', ...context }));
    // In production: send to Sentry.addBreadcrumb or monitoring service
  },
  error: (event: string, error: Error, context: Record<string, any>) => {
    console.error(JSON.stringify({ event, level: 'error', error: error.message, ...context }));
    // In production: Sentry.captureException(error)
  }
};

// Usage
logger.info("payment_processed", { userId: user.id, amount, currency: 'USD' });
```

### Observability Discipline
Correlation IDs: In Go, extract the RequestID from the context.Context and include it in every log entry to trace a request's lifecycle.
Metrics (Prometheus): Expose a /metrics endpoint in the Go backend to track HTTP request duration, error rates (5xx), and database connection pool saturation.
Web Vitals: In Next.js, monitor Core Web Vitals (LCP, FID, CLS) using the useReportWebVitals hook to ensure frontend performance standards.
Semantic Logging: Use consistent keys across backend and frontend (e.g., always user_id in snake_case for Go and userId in camelCase for TS) to facilitate cross-platform log aggregation.
No Log Spam: Avoid logging in tight loops. Use sampling for high-volume telemetry.


## 📚 Useful Resources

### Essential Tools

- **Go (Golang)**: [Official Documentation](https://go.dev) - Language specs and effective Go patterns.
- **Next.js**: [App Router Docs](https://nextjs.org) - Framework guides for React Server Components and Routing.
- **TypeScript**: [TS Handbook](https://www.typescriptlang.org) - Type safety and advanced patterns.
- **Go Chi**: [Lightweight Router](https://github.com) - Standard-library compatible HTTP routing for Go.
- **SQLC**: [Type-safe SQL generator](https://sqlc.dev) - Generate type-safe idiomatic Go from SQL.
- **Zod**: [Schema Validation](https://zod.dev) - TypeScript-first schema declaration and validation.
- **Tailwind CSS**: [Utility-First CSS](https://tailwindcss.com) - Rapid UI development and styling.
- **TanStack Query**: [React Query](https://tanstack.com) - Data fetching, caching, and state sync for React.

### Development Best Practices

- **Effective Go**: [Standard Idiomatic Go](https://go.dev) - Essential for writing clean Go.
- **Go Code Review Comments**: [Common Patterns](https://github.com) - Best practices for Go teams.
- **Next.js Patterns**: [App Router Reference](https://nextjs.org) - Server vs Client components guide.
- **TypeScript Clean Code**: [TS Best Practices](https://github.com) - Writing type-safe and maintainable TS.
- **Google Go Style Guide**: [Go at Google](https://google.github.io) - Comprehensive style guide for Go services.

## ⚠️ Important Notes

- **NEVER ASSUME OR GUESS**: When in doubt about a Go interface implementation or a Next.js Client/Server boundary, ask for clarification.
- **Verify Path Context**: Always confirm if you are in the `/backend` or `/frontend` directory before executing commands or creating files.
- **Maintain Synchronization**: When changing a Backend Go struct that impacts the API, immediately update the corresponding Frontend TypeScript interface/Zod schema.
- **Keep CLAUDE.md Updated**: Update this file whenever you introduce new architectural patterns, core dependencies, or cross-stack conventions.
- **No Test, No Feature**: A feature is only considered "Done" when it has passing Go unit tests and Next.js component/integration tests.
- **Document Your Decisions**: Use the `// Reason:` prefix for non-obvious choices. Future developers (and your future self) will thank you.


## 🔍 Search Command Requirements

**CRITICAL**: Always use `rg` (ripgrep) instead of traditional `grep` and `find` commands for speed and modern filtering:

```bash
# ❌ Don't use grep
grep -r "pattern" .

# ✅ Use rg instead
rg "pattern"

# ❌ Don't use find for file discovery
find . -name "*.go"

# ✅ Use rg for file filtering (Go Backend)
rg --files -g "*.go"

# ✅ Use rg for file filtering (Next.js Frontend)
rg --files -g "*.{ts,tsx}"

# ✅ Search pattern within specific file types
rg "UserService" -g "*.go"
rg "useAuth" -g "*.{ts,tsx}"
```

### Search Discipline
Context Awareness: When searching for API implementation, focus on backend/internal/. When searching for UI components, focus on frontend/src/components/.
Exclusions: rg respects .gitignore by default. Never search inside node_modules/, .next/, or /vendor (Go) unless explicitly required for debugging dependencies.
Fast Discovery: Use rg --files | rg "filename" for quick file location when you don't know the exact path.


### 🛡️ Command Enforcement Rules

Para manter a alta performance neste Monorepo (Go + Next.js), as seguintes restrições de comando são estritamente aplicadas ao Claude Code:

- **Não use `grep`**: Sempre utilize `rg` (ripgrep) para buscas de texto. O `rg` é mais rápido e respeita o `.gitignore` por padrão.
  - *Correto:* `rg "GetUser"` 
  - *Incorreto:* `grep -r "GetUser" .`

- **Não use `find -name`**: Utilize o filtro de arquivos do `rg` para encontrar arquivos específicos por extensão no backend ou frontend.
  - *Busca no Go:* `rg --files -g "*.go"`
  - *Busca no Next.js:* `rg --files -g "*.{ts,tsx}"`

- **Não use `find -exec grep`**: O `rg` já faz a busca recursiva de conteúdo de forma nativa e muito mais eficiente.
  - *Correto:* `rg "Pattern"`
  - *Incorreto:* `find . -type f -exec grep "Pattern" {} +`

### Boas Práticas de Busca por Contexto

- **Busca no Backend:** Sempre foque em arquivos Go ao procurar lógica de negócio:
  `rg "func HandleLogin" -g "*.go"`
- **Busca no Frontend:** Sempre foque em arquivos TS/TSX ao procurar componentes UI ou hooks:
  `rg "useAuth" -g "*.{ts,tsx}"`
- **Descoberta de Assets:** Encontre arquivos de imagem ou SVG de forma eficiente:
  `rg --files -g "*.{svg,png,jpg}"`

## 🚀 GitHub Flow Workflow Summary

main (protected) ←── PR ←── feature/your-feature
        ↓                ↑
     deploy         development

### Daily Workflow:

1. **Sync**: `git checkout main && git pull origin main`
2. **Branch**: `git checkout -b feature/new-feature`
3. **Develop**: Make changes in `/backend` and/or `/frontend` + add tests.
4. **Validate**: 
   - Backend: `go test ./...`
   - Frontend: `npm run type-check && npm test`
5. **Push**: `git push origin feature/new-feature`
6. **PR**: Create PR → Review → Merge to main.

### Merge Rules:
- **No Broken Builds**: Never merge a PR if the Go API or Next.js build fails.
- **Contract Integrity**: If a PR changes a Go struct used by the API, it MUST include the corresponding TypeScript interface update in the same PR.
- **Test Coverage**: PRs for new features must include unit tests for Go services and/or React components.
