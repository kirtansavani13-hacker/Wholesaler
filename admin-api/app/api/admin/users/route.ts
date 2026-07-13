import { NextResponse } from 'next/server'
import { supabaseAdmin, requireSuperAdmin } from '@/lib/supabase'

export async function POST(req: Request) {
  try {
    await requireSuperAdmin(req)
    const { email, password, display_name, role } = await req.json()

    // 1. Create auth user
    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email,
      password,
      email_confirm: true
    })
    
    if (authError) throw authError

    // 2. Create profile row (or update if trigger created it)
    const { error: profileError } = await supabaseAdmin
      .from('profiles')
      .upsert({
        id: authData.user.id,
        display_name,
        role: role || 'user',
        is_active: true
      })

    if (profileError) throw profileError

    return NextResponse.json({ success: true, user: authData.user })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
