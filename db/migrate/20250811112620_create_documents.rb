class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.references :project, null: false, foreign_key: true
      t.string :title
      t.text :content
      t.string :document_type
      t.integer :file_size
      t.boolean :processed

      t.timestamps
    end
  end
end
