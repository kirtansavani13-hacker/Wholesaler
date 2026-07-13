import { NextResponse } from 'next/server'
import { supabaseAdmin, requireSuperAdmin } from '@/lib/supabase'

export async function DELETE(req: Request, { params }: { params: { id: string } }) {
  try {
    await requireSuperAdmin(req)

    const { error } = await supabaseAdmin
      .from('channels')
      .delete()
      .eq('id', params.id)

    if (error) throw error

    return NextResponse.json({ success: true })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
