import React, { useState } from 'react';
import { Secret } from '../types';
import { Copy, Eye, EyeOff, Trash2, Key, Lock, Check, Edit2, Save, X, Plus } from 'lucide-react';
import { motion, AnimatePresence } from 'motion/react';

interface VaultProps {
  secrets: Secret[];
  setSecrets: (secrets: Secret[]) => void;
}

const Vault: React.FC<VaultProps> = ({ secrets, setSecrets }) => {
  const [newKey, setNewKey] = useState('');
  const [newValue, setNewValue] = useState('');
  const [visibleIds, setVisibleIds] = useState<Set<string>>(new Set());
  const [copyStatus, setCopyStatus] = useState<string | null>(null);
  const [isAdding, setIsAdding] = useState(false);
  
  // Editing state
  const [editingId, setEditingId] = useState<string | null>(null);
  const [editKey, setEditKey] = useState('');
  const [editValue, setEditValue] = useState('');

  const addSecret = () => {
    if (!newKey.trim() || !newValue.trim()) return;
    const formattedKey = newKey.trim().toUpperCase().replace(/[^A-Z0-9_]/g, '_');
    const secret: Secret = {
      id: crypto.randomUUID(),
      key: formattedKey,
      value: newValue.trim(),
      createdAt: Date.now()
    };
    setSecrets([...secrets, secret]);
    setNewKey('');
    setNewValue('');
    setIsAdding(false);
  };

  const deleteSecret = (id: string) => {
    setSecrets(secrets.filter(s => s.id !== id));
  };

  const startEditing = (secret: Secret) => {
    setEditingId(secret.id);
    setEditKey(secret.key);
    setEditValue(secret.value);
  };

  const cancelEditing = () => {
    setEditingId(null);
    setEditKey('');
    setEditValue('');
  };

  const saveEdit = () => {
    if (!editingId || !editKey.trim() || !editValue.trim()) return;
    const formattedKey = editKey.trim().toUpperCase().replace(/[^A-Z0-9_]/g, '_');
    setSecrets(secrets.map(s => 
      s.id === editingId 
        ? { ...s, key: formattedKey, value: editValue.trim() } 
        : s
    ));
    cancelEditing();
  };

  const toggleVisibility = (id: string) => {
    const next = new Set(visibleIds);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    setVisibleIds(next);
  };

  const copyToClipboard = (text: string, id: string) => {
    navigator.clipboard.writeText(text);
    setCopyStatus(id);
    setTimeout(() => setCopyStatus(null), 2000);
  };

  return (
    <div className="space-y-6 animate-in fade-in duration-300">
      <AnimatePresence>
        {isAdding ? (
          <motion.div 
            initial={{ opacity: 0, height: 0 }}
            animate={{ opacity: 1, height: 'auto' }}
            exit={{ opacity: 0, height: 0 }}
            className="overflow-hidden"
          >
            <div className="bg-slate-900/60 border border-slate-700 p-4 rounded-xl space-y-4 shadow-inner mb-4">
              <div className="flex items-center justify-between mb-1">
                <div className="flex items-center gap-2">
                  <div className="bg-emerald-500/20 p-1.5 rounded-md">
                    <Lock className="w-4 h-4 text-emerald-500" />
                  </div>
                  <h3 className="text-xs font-bold text-slate-200 uppercase tracking-widest">Add Secure Secret</h3>
                </div>
                <button 
                  onClick={() => setIsAdding(false)}
                  className="text-slate-500 hover:text-slate-300 transition-colors"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>
              
              <p className="text-[10px] text-slate-500 italic">Data is stored locally in your browser and never sent to our servers.</p>

              <div className="grid gap-3">
                <div className="space-y-1">
                  <label className="text-[9px] font-bold text-slate-500 uppercase ml-1">Key Name</label>
                  <input 
                    type="text" 
                    placeholder="e.g. STRIPE_SECRET_KEY"
                    value={newKey}
                    onChange={e => setNewKey(e.target.value)}
                    className="w-full bg-slate-800 border border-slate-700 rounded-lg p-2.5 text-xs text-indigo-300 outline-none focus:ring-1 focus:ring-indigo-500 font-mono transition-all"
                  />
                </div>
                <div className="space-y-1">
                  <label className="text-[9px] font-bold text-slate-500 uppercase ml-1">Secret Value</label>
                  <input 
                    type="password" 
                    placeholder="••••••••••••••••"
                    value={newValue}
                    onChange={e => setNewValue(e.target.value)}
                    className="w-full bg-slate-800 border border-slate-700 rounded-lg p-2.5 text-xs text-slate-100 outline-none focus:ring-1 focus:ring-indigo-500 transition-all"
                  />
                </div>
                <button 
                  onClick={addSecret}
                  disabled={!newKey.trim() || !newValue.trim()}
                  className="w-full bg-indigo-600 hover:bg-indigo-500 disabled:opacity-50 disabled:cursor-not-allowed text-white font-bold py-2.5 rounded-lg text-xs transition-all shadow-lg shadow-indigo-500/10 flex items-center justify-center gap-2"
                >
                  <Key className="w-3.5 h-3.5" />
                  SAVE TO VAULT
                </button>
              </div>
            </div>
          </motion.div>
        ) : (
          <button 
            onClick={() => setIsAdding(true)}
            className="w-full bg-slate-800/50 border border-dashed border-slate-700 hover:border-indigo-500/50 hover:bg-slate-800 p-4 rounded-xl flex items-center justify-center gap-2 text-slate-400 hover:text-indigo-400 transition-all group"
          >
            <Plus className="w-4 h-4 group-hover:scale-110 transition-transform" />
            <span className="text-xs font-bold uppercase tracking-widest">Create New Secret</span>
          </button>
        )}
      </AnimatePresence>

      <div className="space-y-3">
        <h3 className="text-xs font-bold text-slate-500 uppercase tracking-widest px-1">Active Secrets</h3>
        {secrets.length === 0 ? (
          <div className="text-xs text-slate-500 text-center py-12 bg-slate-900/20 rounded-xl border border-dashed border-slate-700">
            <p className="mb-2">Your vault is empty.</p>
            <p className="text-[10px]">Add keys here to use them as {"{{PLACEHOLDERS}}"} in your API configs.</p>
          </div>
        ) : (
          <div className="grid gap-2">
            <AnimatePresence mode="popLayout">
              {secrets.map(s => (
                <motion.div 
                  key={s.id}
                  layout
                  initial={{ opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={{ opacity: 0, scale: 0.95 }}
                  className="bg-slate-800/80 border border-slate-700 p-3 rounded-lg flex items-center justify-between group hover:border-indigo-500/30 transition-all"
                >
                  {editingId === s.id ? (
                    <div className="flex-1 flex flex-col gap-2 mr-2">
                      <input 
                        type="text"
                        value={editKey}
                        onChange={e => setEditKey(e.target.value)}
                        className="bg-slate-900 border border-slate-600 rounded px-2 py-1 text-xs text-indigo-300 font-mono outline-none focus:ring-1 focus:ring-indigo-500"
                        placeholder="KEY_NAME"
                      />
                      <input 
                        type={visibleIds.has(s.id) ? 'text' : 'password'}
                        value={editValue}
                        onChange={e => setEditValue(e.target.value)}
                        className="bg-slate-900 border border-slate-600 rounded px-2 py-1 text-xs text-slate-200 font-mono outline-none focus:ring-1 focus:ring-indigo-500"
                        placeholder="Secret Value"
                      />
                    </div>
                  ) : (
                    <div className="flex flex-col gap-1 overflow-hidden mr-4">
                      <div className="flex items-center gap-2">
                        <span className="text-[10px] font-mono text-indigo-400 font-bold tracking-wider uppercase">
                          {"{{" + s.key + "}}"}
                        </span>
                        <button 
                          onClick={() => copyToClipboard("{{" + s.key + "}}", s.id + '_tag')}
                          className={`flex items-center gap-1 text-[9px] px-1.5 py-0.5 rounded transition-all ${
                            copyStatus === s.id + '_tag' 
                              ? 'bg-emerald-500/20 text-emerald-400' 
                              : 'bg-slate-700 text-slate-400 hover:text-white hover:bg-slate-600'
                          }`}
                          title="Copy Placeholder Tag"
                        >
                          {copyStatus === s.id + '_tag' ? <Check className="w-3 h-3" /> : <Copy className="w-3 h-3" />}
                          {copyStatus === s.id + '_tag' ? 'COPIED' : 'TAG'}
                        </button>
                      </div>
                      <div className="flex items-center gap-2">
                        <input 
                          readOnly
                          type={visibleIds.has(s.id) ? 'text' : 'password'}
                          value={s.value}
                          className="bg-transparent text-xs text-slate-400 w-full outline-none font-mono"
                        />
                      </div>
                    </div>
                  )}

                  <div className="flex items-center gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                    {editingId === s.id ? (
                      <>
                        <button 
                          onClick={saveEdit}
                          title="Save Changes"
                          className="p-1.5 text-emerald-500 hover:bg-emerald-500/10 rounded-md transition-all"
                        >
                          <Save className="w-4 h-4" />
                        </button>
                        <button 
                          onClick={cancelEditing}
                          title="Cancel"
                          className="p-1.5 text-slate-500 hover:bg-slate-700 rounded-md transition-all"
                        >
                          <X className="w-4 h-4" />
                        </button>
                      </>
                    ) : (
                      <>
                        <button 
                          onClick={() => startEditing(s)}
                          title="Edit Secret"
                          className="p-1.5 text-slate-500 hover:text-indigo-400 hover:bg-slate-700 rounded-md transition-all"
                        >
                          <Edit2 className="w-4 h-4" />
                        </button>
                        <button 
                          onClick={() => copyToClipboard(s.value, s.id + '_val')}
                          title="Copy Secret Value"
                          className={`p-1.5 rounded-md transition-all ${
                            copyStatus === s.id + '_val' 
                              ? 'text-emerald-400 bg-emerald-500/10' 
                              : 'text-slate-500 hover:text-indigo-400 hover:bg-slate-700'
                          }`}
                        >
                          {copyStatus === s.id + '_val' ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
                        </button>
                        <button 
                          onClick={() => toggleVisibility(s.id)}
                          title={visibleIds.has(s.id) ? "Hide Secret" : "Show Secret"}
                          className="p-1.5 text-slate-500 hover:text-slate-300 hover:bg-slate-700 rounded-md transition-all"
                        >
                          {visibleIds.has(s.id) ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                        </button>
                        <button 
                          onClick={() => deleteSecret(s.id)}
                          title="Delete Secret"
                          className="p-1.5 text-slate-500 hover:text-red-400 hover:bg-red-500/10 rounded-md transition-all"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </>
                    )}
                  </div>
                </motion.div>
              ))}
            </AnimatePresence>
          </div>
        )}
      </div>
    </div>
  );
};

export default Vault;