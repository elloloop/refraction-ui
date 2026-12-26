import type { FileTreeNode as FileTreeCoreNode } from '@refraction-ui/file-tree'

/** A file or a folder of the tree. */
export interface FileTreeNode extends Omit<FileTreeCoreNode, 'children'> {
  /** What is in it. A node with a list is a folder, also when the list is empty; a file has none. */
  children?: FileTreeNode[]
  /** The markup of an `<svg>` in place of the drawn folder or file. It is as large as those, and has their colour. */
  icon?: string
}
