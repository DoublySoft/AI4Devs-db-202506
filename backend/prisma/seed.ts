import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Starting database seeding...');

  // Clear existing data (optional - comment out if you want to keep existing data)
  console.log('🧹 Clearing existing data...');
  await prisma.interview.deleteMany();
  await prisma.application.deleteMany();
  await prisma.position.deleteMany();
  await prisma.interviewStep.deleteMany();
  await prisma.interviewFlow.deleteMany();
  await prisma.interviewType.deleteMany();
  await prisma.employee.deleteMany();
  await prisma.company.deleteMany();
  await prisma.candidate.deleteMany();
  await prisma.education.deleteMany();
  await prisma.workExperience.deleteMany();
  await prisma.resume.deleteMany();

  // Create Companies
  console.log('🏢 Creating companies...');
  const company1 = await prisma.company.create({
    data: {
      name: 'TechCorp Solutions',
    },
  });

  const company2 = await prisma.company.create({
    data: {
      name: 'InnovateSoft Inc.',
    },
  });

  const company3 = await prisma.company.create({
    data: {
      name: 'Digital Dynamics',
    },
  });

  // Create Interview Types
  console.log('📋 Creating interview types...');
  const phoneScreen = await prisma.interviewType.create({
    data: {
      name: 'Phone Screen',
      description: 'Initial phone conversation to assess candidate fit',
    },
  });

  const technicalInterview = await prisma.interviewType.create({
    data: {
      name: 'Technical Interview',
      description: 'Technical skills assessment and coding challenges',
    },
  });

  const behavioralInterview = await prisma.interviewType.create({
    name: 'Behavioral Interview',
    description: 'Assessment of soft skills and cultural fit',
  });

  const finalInterview = await prisma.interviewType.create({
    data: {
      name: 'Final Interview',
      description: 'Final round with hiring manager and team',
    },
  });

  // Create Interview Flows
  console.log('🔄 Creating interview flows...');
  const standardFlow = await prisma.interviewFlow.create({
    data: {
      description: 'Standard 4-step interview process for technical positions',
    },
  });

  const quickFlow = await prisma.interviewFlow.create({
    data: {
      description: 'Quick 2-step process for junior positions',
    },
  });

  const seniorFlow = await prisma.interviewFlow.create({
    data: {
      description: 'Comprehensive 5-step process for senior positions',
    },
  });

  // Create Interview Steps
  console.log('📝 Creating interview steps...');
  
  // Standard Flow Steps
  await prisma.interviewStep.createMany({
    data: [
      {
        interviewFlowId: standardFlow.id,
        interviewTypeId: phoneScreen.id,
        name: 'Initial Phone Screen',
        orderIndex: 1,
      },
      {
        interviewFlowId: standardFlow.id,
        interviewTypeId: technicalInterview.id,
        name: 'Technical Assessment',
        orderIndex: 2,
      },
      {
        interviewFlowId: standardFlow.id,
        interviewTypeId: behavioralInterview.id,
        name: 'Behavioral Interview',
        orderIndex: 3,
      },
      {
        interviewFlowId: standardFlow.id,
        interviewTypeId: finalInterview.id,
        name: 'Final Interview',
        orderIndex: 4,
      },
    ],
  });

  // Quick Flow Steps
  await prisma.interviewStep.createMany({
    data: [
      {
        interviewFlowId: quickFlow.id,
        interviewTypeId: phoneScreen.id,
        name: 'Quick Phone Screen',
        orderIndex: 1,
      },
      {
        interviewFlowId: quickFlow.id,
        interviewTypeId: technicalInterview.id,
        name: 'Technical Interview',
        orderIndex: 2,
      },
    ],
  });

  // Senior Flow Steps
  await prisma.interviewStep.createMany({
    data: [
      {
        interviewFlowId: seniorFlow.id,
        interviewTypeId: phoneScreen.id,
        name: 'Initial Phone Screen',
        orderIndex: 1,
      },
      {
        interviewFlowId: seniorFlow.id,
        interviewTypeId: technicalInterview.id,
        name: 'Technical Deep Dive',
        orderIndex: 2,
      },
      {
        interviewFlowId: seniorFlow.id,
        interviewTypeId: behavioralInterview.id,
        name: 'Leadership Assessment',
        orderIndex: 3,
      },
      {
        interviewFlowId: seniorFlow.id,
        interviewTypeId: technicalInterview.id,
        name: 'System Design Interview',
        orderIndex: 4,
      },
      {
        interviewFlowId: seniorFlow.id,
        interviewTypeId: finalInterview.id,
        name: 'Executive Interview',
        orderIndex: 5,
      },
    ],
  });

  // Create Employees
  console.log('👥 Creating employees...');
  const employee1 = await prisma.employee.create({
    data: {
      companyId: company1.id,
      name: 'John Smith',
      email: 'john.smith@techcorp.com',
      role: 'Senior Developer',
    },
  });

  const employee2 = await prisma.employee.create({
    data: {
      companyId: company1.id,
      name: 'Sarah Johnson',
      email: 'sarah.johnson@techcorp.com',
      role: 'HR Manager',
    },
  });

  const employee3 = await prisma.employee.create({
    data: {
      companyId: company2.id,
      name: 'Mike Chen',
      email: 'mike.chen@innovatesoft.com',
      role: 'Tech Lead',
    },
  });

  // Create Positions
  console.log('💼 Creating positions...');
  const position1 = await prisma.position.create({
    data: {
      companyId: company1.id,
      interviewFlowId: standardFlow.id,
      title: 'Full Stack Developer',
      description: 'We are looking for a talented Full Stack Developer to join our team',
      status: 'PUBLISHED',
      isVisible: true,
      location: 'San Francisco, CA',
      jobDescription: 'Develop and maintain web applications using modern technologies',
      requirements: '3+ years of experience with React, Node.js, and PostgreSQL',
      responsibilities: 'Build features, fix bugs, and collaborate with the team',
      salaryMin: 80000,
      salaryMax: 120000,
      employmentType: 'FULL_TIME',
      benefits: 'Health insurance, 401k, flexible PTO',
      companyDescription: 'TechCorp Solutions is a leading software company',
      applicationDeadline: new Date('2024-12-31'),
      contactInfo: 'careers@techcorp.com',
    },
  });

  const position2 = await prisma.position.create({
    data: {
      companyId: company1.id,
      interviewFlowId: quickFlow.id,
      title: 'Junior Developer',
      description: 'Entry-level position for recent graduates',
      status: 'PUBLISHED',
      isVisible: true,
      location: 'Remote',
      jobDescription: 'Learn and grow with our development team',
      requirements: 'Computer Science degree or equivalent',
      responsibilities: 'Assist with development tasks and learn from seniors',
      salaryMin: 50000,
      salaryMax: 70000,
      employmentType: 'FULL_TIME',
      benefits: 'Health insurance, learning budget',
      companyDescription: 'TechCorp Solutions is a leading software company',
      applicationDeadline: new Date('2024-12-31'),
      contactInfo: 'careers@techcorp.com',
    },
  });

  const position3 = await prisma.position.create({
    data: {
      companyId: company2.id,
      interviewFlowId: seniorFlow.id,
      title: 'Senior Software Engineer',
      description: 'Lead technical initiatives and mentor junior developers',
      status: 'PUBLISHED',
      isVisible: true,
      location: 'New York, NY',
      jobDescription: 'Design and implement scalable software solutions',
      requirements: '5+ years of experience, strong leadership skills',
      responsibilities: 'Technical leadership, architecture decisions, mentoring',
      salaryMin: 120000,
      salaryMax: 180000,
      employmentType: 'FULL_TIME',
      benefits: 'Comprehensive benefits package, equity',
      companyDescription: 'InnovateSoft Inc. is a fast-growing startup',
      applicationDeadline: new Date('2024-12-31'),
      contactInfo: 'talent@innovatesoft.com',
    },
  });

  // Create Candidates
  console.log('👤 Creating candidates...');
  const candidate1 = await prisma.candidate.create({
    data: {
      firstName: 'Alice',
      lastName: 'Brown',
      email: 'alice.brown@email.com',
      phone: '+1-555-0101',
      address: '123 Main St, San Francisco, CA',
    },
  });

  const candidate2 = await prisma.candidate.create({
    data: {
      firstName: 'Bob',
      lastName: 'Wilson',
      email: 'bob.wilson@email.com',
      phone: '+1-555-0102',
      address: '456 Oak Ave, New York, NY',
    },
  });

  const candidate3 = await prisma.candidate.create({
    data: {
      firstName: 'Carol',
      lastName: 'Davis',
      email: 'carol.davis@email.com',
      phone: '+1-555-0103',
      address: '789 Pine Rd, Austin, TX',
    },
  });

  // Create Applications
  console.log('📝 Creating applications...');
  const application1 = await prisma.application.create({
    data: {
      positionId: position1.id,
      candidateId: candidate1.id,
      status: 'UNDER_REVIEW',
      notes: 'Strong technical background, good communication skills',
    },
  });

  const application2 = await prisma.application.create({
    data: {
      positionId: position1.id,
      candidateId: candidate2.id,
      status: 'PENDING',
      notes: 'Recent graduate, shows potential',
    },
  });

  const application3 = await prisma.application.create({
    data: {
      positionId: position3.id,
      candidateId: candidate3.id,
      status: 'INTERVIEW_SCHEDULED',
      notes: 'Experienced developer, good cultural fit',
    },
  });

  // Create Interviews
  console.log('🎯 Creating interviews...');
  await prisma.interview.create({
    data: {
      applicationId: application1.id,
      interviewStepId: (await prisma.interviewStep.findFirst({
        where: { interviewFlowId: standardFlow.id, orderIndex: 1 },
      }))!.id,
      employeeId: employee1.id,
      interviewDate: new Date('2024-01-15T10:00:00Z'),
      result: 'PASSED',
      score: 85,
      notes: 'Excellent technical skills, good communication',
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application3.id,
      interviewStepId: (await prisma.interviewStep.findFirst({
        where: { interviewFlowId: seniorFlow.id, orderIndex: 1 },
      }))!.id,
      employeeId: employee3.id,
      interviewDate: new Date('2024-01-16T14:00:00Z'),
      result: 'PENDING',
      notes: 'Scheduled for technical deep dive',
    },
  });

  // Create sample education and work experience
  console.log('🎓 Creating education records...');
  await prisma.education.create({
    data: {
      candidateId: candidate1.id,
      institution: 'Stanford University',
      title: 'Bachelor of Science in Computer Science',
      startDate: new Date('2018-09-01'),
      endDate: new Date('2022-06-01'),
    },
  });

  await prisma.education.create({
    data: {
      candidateId: candidate2.id,
      institution: 'MIT',
      title: 'Master of Engineering in Software Engineering',
      startDate: new Date('2020-09-01'),
      endDate: new Date('2022-06-01'),
    },
  });

  console.log('💼 Creating work experience records...');
  await prisma.workExperience.create({
    data: {
      candidateId: candidate1.id,
      company: 'Google',
      position: 'Software Engineer',
      description: 'Developed scalable web applications',
      startDate: new Date('2022-07-01'),
      endDate: new Date('2023-12-01'),
    },
  });

  await prisma.workExperience.create({
    data: {
      candidateId: candidate3.id,
      company: 'Microsoft',
      position: 'Senior Developer',
      description: 'Led development of enterprise applications',
      startDate: new Date('2020-03-01'),
      endDate: new Date('2023-11-01'),
    },
  });

  console.log('✅ Database seeding completed successfully!');
  console.log('\n📊 Summary of created data:');
  console.log(`- Companies: ${await prisma.company.count()}`);
  console.log(`- Employees: ${await prisma.employee.count()}`);
  console.log(`- Interview Types: ${await prisma.interviewType.count()}`);
  console.log(`- Interview Flows: ${await prisma.interviewFlow.count()}`);
  console.log(`- Interview Steps: ${await prisma.interviewStep.count()}`);
  console.log(`- Positions: ${await prisma.position.count()}`);
  console.log(`- Candidates: ${await prisma.candidate.count()}`);
  console.log(`- Applications: ${await prisma.application.count()}`);
  console.log(`- Interviews: ${await prisma.interview.count()}`);
  console.log(`- Education Records: ${await prisma.education.count()}`);
  console.log(`- Work Experience Records: ${await prisma.workExperience.count()}`);
}

main()
  .catch((e) => {
    console.error('❌ Error during seeding:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
