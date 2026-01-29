import React, { useState } from 'react';
import { Layout, Server, Database, Shield, Activity, Plus, Search } from 'lucide-react';

const App: React.FC = () => {
  const [activeTab, setActiveTab] = useState('dashboard');

  const renderContent = () => {
    switch (activeTab) {
      case 'dashboard':
        return <DashboardView />;
      case 'ec2':
        return <EC2View />;
      case 's3':
        return <S3View />;
      case 'iam':
        return <IAMView />;
      default:
        return <DashboardView />;
    }
  };

  return (
    <div className="App">
      {/* Sidebar */}
      <div className="sidebar">
        <div className="logo">
          <Activity size={28} />
          <span>AWS Clone</span>
        </div>
        <nav>
          <NavItem icon={<Layout size={20} />} label="Dashboard" active={activeTab === 'dashboard'} onClick={() => setActiveTab('dashboard')} />
          <NavItem icon={<Server size={20} />} label="EC2 Compute" active={activeTab === 'ec2'} onClick={() => setActiveTab('ec2')} />
          <NavItem icon={<Database size={20} />} label="S3 Storage" active={activeTab === 's3'} onClick={() => setActiveTab('s3')} />
          <NavItem icon={<Shield size={20} />} label="IAM Access" active={activeTab === 'iam'} onClick={() => setActiveTab('iam')} />
        </nav>
      </div>

      {/* Main Content */}
      <div className="main-content">
        <header style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '3rem' }}>
          <div>
            <h1 style={{ fontSize: '1.875rem' }}>{activeTab.charAt(0).toUpperCase() + activeTab.slice(1)}</h1>
            <p style={{ color: '#94a3b8', marginTop: '0.25rem' }}>Manage your cloud resources and infrastructure</p>
          </div>
          <div style={{ display: 'flex', gap: '1rem', alignItems: 'center' }}>
            <div style={{ position: 'relative' }}>
              <Search size={18} style={{ position: 'absolute', left: '12px', top: '50%', transform: 'translateY(-50%)', color: '#64748b' }} />
              <input
                type="text"
                placeholder="Search resources..."
                style={{ background: '#1e293b', border: '1px solid #334155', borderRadius: '8px', padding: '0.5rem 1rem 0.5rem 2.5rem', color: 'white', width: '280px' }}
              />
            </div>
            <div style={{ width: '32px', height: '32px', borderRadius: '50%', background: '#38bdf8', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold', fontSize: '14px' }}>SA</div>
          </div>
        </header>

        {renderContent()}
      </div>
    </div>
  );
};

const NavItem = ({ icon, label, active, onClick }: { icon: any, label: string, active: boolean, onClick: () => void }) => (
  <div className={`nav-item ${active ? 'active' : ''}`} onClick={onClick}>
    {icon}
    <span>{label}</span>
  </div>
);

const DashboardView = () => (
  <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '1.5rem' }}>
    <StatCard label="Total Instances" value="12" sub="8 Running" />
    <StatCard label="Storage Capacity" value="4.2 TB" sub="24 Buckets" />
    <StatCard label="IAM Users" value="8" sub="2 Admins" />
    <div className="glass-card" style={{ gridColumn: 'span 3', minHeight: '300px' }}>
      <h3 style={{ marginBottom: '1.5rem' }}>Recent Activity</h3>
      <table style={{ width: '100%', borderCollapse: 'collapse' }}>
        <thead>
          <tr style={{ textAlign: 'left', borderBottom: '1px solid #334155', color: '#64748b' }}>
            <th style={{ padding: '0.75rem' }}>Action</th>
            <th style={{ padding: '0.75rem' }}>Resource</th>
            <th style={{ padding: '0.75rem' }}>User</th>
            <th style={{ padding: '0.75rem' }}>Time</th>
          </tr>
        </thead>
        <tbody>
          <TableRow action="RunInstance" resource="i-09fca9283" user="admin" time="2 mins ago" />
          <TableRow action="CreateBucket" resource="prod-assets" user="developer-1" time="15 mins ago" />
          <TableRow action="PutObject" resource="config.json" user="system" time="1 hour ago" />
        </tbody>
      </table>
    </div>
  </div>
);

const EC2View = () => (
  <div>
    <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '1.5rem' }}>
      <button className="btn btn-primary" style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
        <Plus size={18} /> Launch Instance
      </button>
    </div>
    <div className="glass-card">
      <table style={{ width: '100%', borderCollapse: 'collapse' }}>
        <thead>
          <tr style={{ textAlign: 'left', borderBottom: '1px solid #334155', color: '#64748b' }}>
            <th style={{ padding: '0.75rem' }}>Instance ID</th>
            <th style={{ padding: '0.75rem' }}>Type</th>
            <th style={{ padding: '0.75rem' }}>State</th>
            <th style={{ padding: '0.75rem' }}>Public IP</th>
            <th style={{ padding: '0.75rem' }}>Launch Time</th>
          </tr>
        </thead>
        <tbody>
          <InstanceRow id="i-04a4e521" type="t2.micro" state="Running" ip="18.232.12.1" time="2023-10-25 14:20" />
          <InstanceRow id="i-0b32c58a" type="m5.large" state="Running" ip="54.12.89.231" time="2023-10-24 09:15" />
          <InstanceRow id="i-0f922c11" type="t2.small" state="Stopped" ip="-" time="2023-10-20 18:45" />
        </tbody>
      </table>
    </div>
  </div>
);

const S3View = () => (
  <div>
    <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '1.5rem' }}>
      <button className="btn btn-primary" style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
        <Plus size={18} /> Create Bucket
      </button>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: '1.5rem' }}>
      <BucketCard name="production-backups" region="us-east-1" objects="124" />
      <BucketCard name="user-uploads" region="us-west-2" objects="8,432" />
      <BucketCard name="static-assets" region="eu-central-1" objects="45" />
      <BucketCard name="logs-archive" region="us-east-1" objects="567" />
    </div>
  </div>
);

const IAMView = () => {
  const [showCreate, setShowCreate] = useState(false);
  const [username, setUsername] = useState('');

  const handleCreate = async () => {
    // API call would go here
    console.log("Creating user:", username);
    setShowCreate(false);
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '1.5rem' }}>
        <button className="btn btn-primary" onClick={() => setShowCreate(true)} style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <Plus size={18} /> Create User
        </button>
      </div>

      {showCreate && (
        <div className="glass-card" style={{ marginBottom: '1.5rem', animation: 'fadeIn 0.3s ease' }}>
          <h3>Add New IAM User</h3>
          <div style={{ marginTop: '1rem', display: 'flex', gap: '1rem' }}>
            <input
              type="text"
              placeholder="Username"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              style={{ flex: 1, background: '#1e293b', border: '1px solid #334155', borderRadius: '8px', padding: '0.5rem 1rem', color: 'white' }}
            />
            <button className="btn btn-primary" onClick={handleCreate}>Create</button>
            <button className="btn" style={{ background: '#334155' }} onClick={() => setShowCreate(false)}>Cancel</button>
          </div>
        </div>
      )}

      <div className="glass-card">
        <h3 style={{ marginBottom: '1.5rem' }}>Users</h3>
        <table style={{ width: '100%', borderCollapse: 'collapse' }}>
          <thead>
            <tr style={{ textAlign: 'left', borderBottom: '1px solid #334155', color: '#64748b' }}>
              <th style={{ padding: '0.75rem' }}>User Name</th>
              <th style={{ padding: '0.75rem' }}>Groups</th>
              <th style={{ padding: '0.75rem' }}>Last Activity</th>
              <th style={{ padding: '0.75rem' }}>Created At</th>
            </tr>
          </thead>
          <tbody>
            <IAMUserRow name="admin" groups="Admins, Developers" activity="Today" created="2023-01-10" />
            <IAMUserRow name="developer-1" groups="Developers" activity="2 hours ago" created="2023-05-15" />
            <IAMUserRow name="billing-app" groups="Finance" activity="1 hour ago" created="2023-08-22" />
          </tbody>
        </table>
      </div>
    </div>
  );
};

const StatCard = ({ label, value, sub }: any) => (
  <div className="glass-card">
    <div style={{ color: '#94a3b8', fontSize: '0.875rem', marginBottom: '0.5rem' }}>{label}</div>
    <div style={{ fontSize: '1.5rem', fontWeight: '700' }}>{value}</div>
    <div style={{ fontSize: '0.75rem', color: '#38bdf8', marginTop: '0.25rem' }}>{sub}</div>
  </div>
);

const TableRow = ({ action, resource, user, time }: any) => (
  <tr style={{ borderBottom: '1px solid rgba(255,255,255,0.05)' }}>
    <td style={{ padding: '0.75rem' }}>{action}</td>
    <td style={{ padding: '0.75rem', fontFamily: 'monospace', color: '#38bdf8' }}>{resource}</td>
    <td style={{ padding: '0.75rem' }}>{user}</td>
    <td style={{ padding: '0.75rem', color: '#64748b' }}>{time}</td>
  </tr>
);

const InstanceRow = ({ id, type, state, ip, time }: any) => (
  <tr style={{ borderBottom: '1px solid rgba(255,255,255,0.05)' }}>
    <td style={{ padding: '0.75rem', fontFamily: 'monospace', color: '#38bdf8' }}>{id}</td>
    <td style={{ padding: '0.75rem' }}>{type}</td>
    <td style={{ padding: '0.75rem' }}>
      <span className={`status-badge ${state === 'Running' ? 'status-running' : ''}`} style={{ background: state === 'Stopped' ? 'rgba(239, 68, 68, 0.2)' : '', color: state === 'Stopped' ? '#f87171' : '' }}>
        {state}
      </span>
    </td>
    <td style={{ padding: '0.75rem' }}>{ip}</td>
    <td style={{ padding: '0.75rem', color: '#64748b' }}>{time}</td>
  </tr>
);

const BucketCard = ({ name, region, objects }: any) => (
  <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem' }}>
    <Database size={32} style={{ color: '#38bdf8', marginBottom: '0.5rem' }} />
    <span style={{ fontWeight: '600', fontSize: '1.1rem' }}>{name}</span>
    <span style={{ color: '#64748b', fontSize: '0.8rem' }}>{region} • {objects} objects</span>
    <button style={{ background: 'transparent', border: '1px solid #334155', color: '#94a3b8', borderRadius: '4px', padding: '0.25rem', marginTop: '0.5rem', fontSize: '0.75rem', cursor: 'pointer' }}>View Details</button>
  </div>
);

const IAMUserRow = ({ name, groups, activity, created }: any) => (
  <tr style={{ borderBottom: '1px solid rgba(255,255,255,0.05)' }}>
    <td style={{ padding: '0.75rem', fontWeight: '500' }}>{name}</td>
    <td style={{ padding: '0.75rem' }}>{groups}</td>
    <td style={{ padding: '0.75rem', color: '#64748b' }}>{activity}</td>
    <td style={{ padding: '0.75rem' }}>{created}</td>
  </tr>
);

export default App;
