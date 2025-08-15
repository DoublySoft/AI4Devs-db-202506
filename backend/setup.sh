#!/bin/bash

# AI4Devs Database Setup Script
# This script sets up the complete database environment

set -e

echo "🚀 Starting AI4Devs Database Setup..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is running
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    print_success "Docker is running"
}

# Check if PostgreSQL container exists and is running
check_postgres_container() {
    if docker ps -q -f name=ai4devs-postgres | grep -q .; then
        print_status "PostgreSQL container is already running"
        return 0
    elif docker ps -aq -f name=ai4devs-postgres | grep -q .; then
        print_status "PostgreSQL container exists but is not running. Starting it..."
        docker start ai4devs-postgres
        sleep 5
        return 0
    else
        return 1
    fi
}

# Start PostgreSQL container
start_postgres() {
    print_status "Starting PostgreSQL container..."
    docker run --name ai4devs-postgres \
        -e POSTGRES_DB=ai4devs_db \
        -e POSTGRES_USER=postgres \
        -e POSTGRES_PASSWORD=password \
        -p 5432:5432 \
        -d postgres:15
    
    print_status "Waiting for PostgreSQL to be ready..."
    sleep 10
    
    # Test connection
    for i in {1..30}; do
        if docker exec ai4devs-postgres pg_isready -U postgres > /dev/null 2>&1; then
            print_success "PostgreSQL is ready!"
            break
        fi
        if [ $i -eq 30 ]; then
            print_error "PostgreSQL failed to start within 30 seconds"
            exit 1
        fi
        sleep 1
    done
}

# Check if .env file exists
check_env() {
    if [ ! -f .env ]; then
        print_warning ".env file not found. Creating one..."
        cat > .env << EOF
# Database connection
DATABASE_URL="postgresql://postgres:password@localhost:5432/ai4devs_db"

# Node environment
NODE_ENV=development
EOF
        print_success ".env file created"
    else
        print_success ".env file exists"
    fi
}

# Install dependencies
install_deps() {
    print_status "Installing dependencies..."
    npm install
    print_success "Dependencies installed"
}

# Generate Prisma client
generate_prisma() {
    print_status "Generating Prisma client..."
    npm run prisma:generate
    print_success "Prisma client generated"
}

# Run database migrations
run_migrations() {
    print_status "Running database migrations..."
    npm run prisma:migrate
    print_success "Migrations completed"
}

# Seed the database
seed_database() {
    print_status "Seeding the database..."
    npm run prisma:seed
    print_success "Database seeded successfully"
}

# Verify setup
verify_setup() {
    print_status "Verifying database setup..."
    
    # Check if tables exist
    table_count=$(docker exec ai4devs-postgres psql -U postgres -d ai4devs_db -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';" | tr -d ' ')
    
    if [ "$table_count" -ge 12 ]; then
        print_success "Database setup verified! Found $table_count tables"
    else
        print_warning "Database setup may be incomplete. Found $table_count tables (expected 12+)"
    fi
    
    # Show sample data
    print_status "Sample data summary:"
    docker exec ai4devs-postgres psql -U postgres -d ai4devs_db -c "
    SELECT 
        'companies' as table_name, COUNT(*) as count FROM companies
    UNION ALL
    SELECT 'positions', COUNT(*) FROM positions
    UNION ALL
    SELECT 'candidates', COUNT(*) FROM candidates
    UNION ALL
    SELECT 'applications', COUNT(*) FROM applications
    UNION ALL
    SELECT 'interviews', COUNT(*) FROM interviews
    ORDER BY table_name;
    "
}

# Main setup function
main() {
    print_status "Checking prerequisites..."
    check_docker
    
    print_status "Setting up PostgreSQL..."
    if ! check_postgres_container; then
        start_postgres
    fi
    
    print_status "Checking environment configuration..."
    check_env
    
    print_status "Installing dependencies..."
    install_deps
    
    print_status "Setting up Prisma..."
    generate_prisma
    
    print_status "Setting up database schema..."
    run_migrations
    
    print_status "Populating database with sample data..."
    seed_database
    
    print_status "Final verification..."
    verify_setup
    
    echo ""
    print_success "🎉 Setup completed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. Start the development server: npm run dev"
    echo "2. Open Prisma Studio: npm run prisma:studio"
    echo "3. View the database in pgAdmin or any PostgreSQL client"
    echo ""
    echo "Database connection details:"
    echo "  Host: localhost"
    echo "  Port: 5432"
    echo "  Database: ai4devs_db"
    echo "  Username: postgres"
    echo "  Password: password"
    echo ""
    echo "Useful commands:"
    echo "  npm run prisma:studio    - Open Prisma Studio"
    echo "  npm run prisma:reset     - Reset database"
    echo "  npm run prisma:seed      - Re-seed database"
    echo "  npm run prisma:migrate   - Run new migrations"
}

# Run main function
main "$@"
