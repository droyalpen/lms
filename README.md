# AI-Powered Learning Management System (LMS)

An all-in-one, AI-powered platform that merges the functionality of a Learning Management System (LMS) with a collaborative workspace. The platform enables students (mentees) to learn through structured courses, collaborate together, and receive personalized guidance from an AI learning assistant. Mentors can manage courses, track student progress, and host one-on-one sessions.

## Project Overview

This platform is designed to be:
- **Secure**: Enterprise-grade security with encryption at rest and in transit
- **Highly Performant**: Scalable architecture to handle thousands of concurrent users
- **Cost-Effective**: Optimized resource usage and auto-scaling capabilities
- **Easily Maintainable**: Infrastructure as Code with Terraform

## Architecture

The platform consists of:
- **Frontend**: Web application for students and mentors
- **Backend API**: RESTful API for course management, user management, and collaboration features
- **AI Services**: Learning assistant for personalized guidance and course recommendations
- **Database**: Persistent storage for courses, users, progress tracking, and collaboration data
- **File Storage**: Storage for course materials, documents, and media files

## Infrastructure

This project uses Terraform for infrastructure provisioning on AWS. The infrastructure is designed with:
- Environment awareness (dev/prod) within the same AWS account
- Modular architecture for reusability and maintainability
- Security best practices (VPC, encryption, IAM)
- Monitoring and logging capabilities
- Auto-scaling and high availability

## Getting Started

See the [docs/infrastructure/README.md](docs/infrastructure/README.md) for detailed infrastructure setup instructions.

